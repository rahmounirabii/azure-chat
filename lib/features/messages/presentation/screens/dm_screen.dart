import 'dart:async';
import 'dart:io';

import 'package:azure_chat/app/di.dart';
import 'package:azure_chat/core/localization/generated/app_localizations.dart';
import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/theme/seasonal/seasonal_skin.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/core/widgets/floating_composer.dart';
import 'package:azure_chat/core/widgets/state_views.dart';
import 'package:azure_chat/features/messages/domain/conversation.dart';
import 'package:azure_chat/features/messages/presentation/state/messages_providers.dart';
import 'package:azure_chat/features/messages/presentation/widgets/voice_bubble.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// Conversation privée (D8-40) : texte, vocal, image, cadeau — avec
/// réponse automatique simulée de l'interlocuteur.
class DmScreen extends ConsumerStatefulWidget {
  /// Crée l'écran pour [conversation].
  const DmScreen({required this.conversation, super.key});

  /// Conversation affichée.
  final Conversation conversation;

  @override
  ConsumerState<DmScreen> createState() => _DmScreenState();
}

class _DmScreenState extends ConsumerState<DmScreen> {
  var _uploading = false;
  final _recorder = AudioRecorder();
  var _recording = false;
  var _recSeconds = 0;
  Timer? _recTimer;
  StreamSubscription<Amplitude>? _ampSub;
  // Historique d'amplitude (0..1) pour le waveform vivant.
  final _levels = <double>[];

  // Header de date flottant (façon WhatsApp) : positions visibles +
  // jour du message en haut du viewport + estompage à l'arrêt.
  final _positions = ItemPositionsListener.create();
  DateTime? _floatingDay;
  var _showFloating = false;
  Timer? _floatingTimer;

  @override
  void initState() {
    super.initState();
    unawaited(
      ref.read(dmProvider.notifier).ensureLoaded(widget.conversation.id),
    );
    _positions.itemPositions.addListener(_onPositions);
  }

  /// Recalcule le jour du message en HAUT du viewport et affiche le
  /// header flottant (qui s'estompe ~1,2 s après l'arrêt du scroll).
  void _onPositions() {
    final positions = _positions.itemPositions.value;
    if (positions.isEmpty) return;
    final messages =
        ref.read(dmProvider)[widget.conversation.id] ?? const [];
    if (messages.isEmpty) return;
    // Item le plus haut visible = plus petit itemTrailingEdge > 0.
    final top = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((a, b) => a.itemTrailingEdge < b.itemTrailingEdge ? a : b);
    // reverse:true → index d'affichage i ↔ message[len-1-i].
    final mi = messages.length - 1 - top.index;
    if (mi < 0 || mi >= messages.length) return;
    final day = messages[mi].createdAt;
    if (day == null) return;
    setState(() {
      _floatingDay = day;
      _showFloating = true;
    });
    _floatingTimer?.cancel();
    _floatingTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _showFloating = false);
    });
  }

  @override
  void dispose() {
    _recTimer?.cancel();
    _floatingTimer?.cancel();
    _positions.itemPositions.removeListener(_onPositions);
    unawaited(_ampSub?.cancel());
    unawaited(_recorder.dispose());
    super.dispose();
  }

  /// Démarre l'enregistrement d'une note vocale (best practice :
  /// barre dédiée avec minuterie, annuler, envoyer). Sans micro
  /// autorisé ou hors mode API → vocal de démo (durée seule).
  Future<void> _startRecording() async {
    final l10n = AppLocalizations.of(context);
    final media = ref.read(mediaApiProvider);
    if (media == null) {
      // Démo : message vocal décoratif (pas de fichier).
      ref.read(dmProvider.notifier).send(
            widget.conversation.id,
            type: DmType.voice,
            voiceSeconds: 5 + DateTime.now().second % 20,
          );
      return;
    }
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.permissionMicTitle)),
        );
      }
      return;
    }
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    if (!mounted) return;
    setState(() {
      _recording = true;
      _recSeconds = 0;
      _levels.clear();
    });
    _recTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recSeconds++);
    });
    // Waveform vivant : amplitude réelle du micro (dBFS → 0..1).
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 90))
        .listen((amp) {
      if (!mounted) return;
      final level = ((amp.current + 45) / 45).clamp(0.0, 1.0);
      setState(() {
        _levels.add(level);
        if (_levels.length > 48) _levels.removeAt(0);
      });
    });
  }

  /// Annule l'enregistrement (jette le fichier).
  Future<void> _cancelRecording() async {
    _recTimer?.cancel();
    await _ampSub?.cancel();
    final path = await _recorder.stop();
    if (path != null) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // Fichier déjà absent : sans conséquence.
      }
    }
    if (mounted) setState(() => _recording = false);
  }

  /// Arrête, téléverse et envoie la note vocale.
  Future<void> _stopAndSendRecording() async {
    final l10n = AppLocalizations.of(context);
    final media = ref.read(mediaApiProvider);
    _recTimer?.cancel();
    await _ampSub?.cancel();
    final seconds = _recSeconds;
    final path = await _recorder.stop();
    if (!mounted) return;
    setState(() => _recording = false);
    if (path == null || media == null || seconds < 1) return;
    setState(() => _uploading = true);
    try {
      final bytes = await File(path).readAsBytes();
      final url = await media.upload(bytes, 'audio/mp4', 'voice.m4a');
      ref.read(dmProvider.notifier).send(
            widget.conversation.id,
            type: DmType.voice,
            voiceSeconds: seconds,
            voiceUrl: url,
          );
      await File(path).delete().catchError((_) => File(path));
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorTitle)),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _sendText(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    ref
        .read(dmProvider.notifier)
        .send(widget.conversation.id, type: DmType.text, text: text);
  }

  /// Image **réelle** : galerie → compression (`image_picker`) → upload
  /// Blob → message avec l'URL publique. En démo (sans API), placeholder.
  Future<void> _pickAndSendImage() async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(dmProvider.notifier);
    final media = ref.read(mediaApiProvider);
    if (media == null) {
      final count =
          ref.read(dmProvider)[widget.conversation.id]?.length ?? 0;
      notifier.send(
        widget.conversation.id,
        type: DmType.image,
        text: l10n.imageMessage,
        imageUrl: 'https://picsum.photos/seed/azdm$count/400/260',
      );
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80, // re-encode JPEG : compression côté client.
    );
    if (picked == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      final bytes = await picked.readAsBytes();
      final url = await media.upload(bytes, 'image/jpeg', 'chat.jpg');
      notifier.send(
        widget.conversation.id,
        type: DmType.image,
        imageUrl: url,
      );
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorTitle)),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = Theme.of(context).extension<SeasonalSkin>()!;
    // Modération serveur (9.2) : envoi refusé → avertissement clair
    // (le message a déjà été retiré du fil par le notifier).
    ref.listen(dmModerationTickProvider, (previous, next) {
      if (previous != null && next > previous) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.contentBlocked)),
        );
      }
    });
    final messages =
        ref.watch(dmProvider)[widget.conversation.id] ?? const [];
    final notifier = ref.read(dmProvider.notifier);
    final peer = widget.conversation.peer;
    // Pastille vivante : présence temps réel > valeur de la conversation.
    final isOnline = ref.watch(presenceProvider)[peer.id] ??
        widget.conversation.isOnline;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAvatar(
              initials: peer.initials,
              imageUrl: peer.avatarUrl,
              size: 34,
              showOnlineDot: true,
              isOnline: isOnline,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(peer.name, style: AppTypography.title),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: skin.pageBackground),
        child: Column(
          children: [
            Expanded(
              // Stack : la liste + le header de date FLOTTANT au-dessus
              // (façon WhatsApp), visible pendant le scroll puis estompé.
              child: Stack(
                children: [
                  ScrollablePositionedList.builder(
                    reverse: true,
                    itemPositionsListener: _positions,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: messages.length,
                    itemBuilder: (context, i) {
                      final k = messages.length - 1 - i;
                      final message = messages[k];
                      // Séparateur de jour inline : au-dessus du 1er
                      // message du jour (comparé au plus ancien).
                      final older = k > 0 ? messages[k - 1] : null;
                      final showDay = message.createdAt != null &&
                          (older?.createdAt == null ||
                              !_sameDay(
                                older!.createdAt!,
                                message.createdAt!,
                              ));
                      // Clé stable par message : sinon la liste recycle
                      // l'état des bulles (et le lecteur audio chargé)
                      // vers un autre message → mauvais son joué.
                      return Padding(
                        key: ValueKey(message.id),
                        padding: const EdgeInsetsDirectional.only(
                          bottom: AppSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            if (showDay)
                              _DaySeparator(date: message.createdAt!),
                            _DmBubble(message: message),
                          ],
                        ),
                      );
                    },
                  ),
                  // Header de date flottant.
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    start: 0,
                    end: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _showFloating && _floatingDay != null
                            ? 1
                            : 0,
                        duration: const Duration(milliseconds: 250),
                        child: _floatingDay == null
                            ? const SizedBox.shrink()
                            : _DaySeparator(date: _floatingDay!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Upload média en cours (image/vocal) : fil de progression.
            if (_uploading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.gold400,
                backgroundColor: Colors.transparent,
              ),
            // Barre d'action : pièces jointes + déclencheur — la saisie
            // réelle se fait dans le composer flottant (même pattern que
            // le salon : anim d'ouverture, plein écran mobile, 560 dp
            // centré sur tablette).
            SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                // Enregistrement en cours → barre dédiée ; sinon barre
                // d'action normale.
                child: _recording
                    ? _RecordingBar(
                        seconds: _recSeconds,
                        levels: _levels,
                        onCancel: () => unawaited(_cancelRecording()),
                        onSend: () => unawaited(_stopAndSendRecording()),
                      )
                    : Row(
                        children: [
                          _AttachAction(
                            icon: Icons.card_giftcard,
                            color: AppColors.gold400,
                            onTap: () => notifier.send(
                              widget.conversation.id,
                              type: DmType.gift,
                              text: l10n.giftDmText,
                              giftEmoji: '🌹',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _AttachAction(
                            icon: Icons.image,
                            color: AppColors.wealthCyan,
                            onTap: () => unawaited(_pickAndSendImage()),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _AttachAction(
                            icon: Icons.mic,
                            color: AppColors.cpMagenta,
                            onTap: () => unawaited(_startRecording()),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ComposerTrigger(
                              hint: l10n.chatHint,
                              onTap: () => unawaited(
                                showFloatingComposer(
                                  context,
                                  hint: l10n.chatHint,
                                  onSend: _sendText,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre d'enregistrement vocal : point rouge vivant, minuterie, onde,
/// annuler (✕) et envoyer (➤). Affichée pendant la capture.
class _RecordingBar extends StatelessWidget {
  const _RecordingBar({
    required this.seconds,
    required this.levels,
    required this.onCancel,
    required this.onSend,
  });

  final int seconds;
  final List<double> levels;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
          onPressed: onCancel,
          tooltip: l10n.cancel,
        ),
        const _RecordingDot(),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
          style: AppTypography.bodyStrong,
        ),
        const SizedBox(width: AppSpacing.md),
        // Waveform vivant : piloté par l'amplitude réelle du micro.
        Expanded(
          child: SizedBox(
            height: 28,
            child: CustomPaint(
              painter: _LiveWaveformPainter(levels: levels),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppGradients.gold,
            shape: BoxShape.circle,
            boxShadow: AppShadows.goldGlow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                Feel.success();
                onSend();
              },
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.send_rounded,
                  color: Color(0xFF231A05),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Waveform vivant : barres défilant de droite à gauche, hauteur =
/// amplitude réelle du micro (les plus récentes à droite, en or vif).
class _LiveWaveformPainter extends CustomPainter {
  _LiveWaveformPainter({required this.levels});

  final List<double> levels;

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty) return;
    const barW = 3.0;
    const gap = 3.0;
    const step = barW + gap;
    final maxBars = (size.width / step).floor();
    final shown = levels.length > maxBars
        ? levels.sublist(levels.length - maxBars)
        : levels;
    final mid = size.height / 2;
    for (var i = 0; i < shown.length; i++) {
      // Les plus récentes (à droite) plus vives ; minimum visible.
      final h = (4 + shown[i] * (size.height - 4)).clamp(4.0, size.height);
      final x = size.width - (shown.length - i) * step;
      final recent = i / shown.length; // 0 (ancien) → 1 (récent)
      final paint = Paint()
        ..color = Color.lerp(
          AppColors.gold600,
          AppColors.gold400,
          recent,
        )!
        ..strokeWidth = barW
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x, mid - h / 2),
        Offset(x, mid + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LiveWaveformPainter oldDelegate) =>
      oldDelegate.levels.length != levels.length ||
      (levels.isNotEmpty &&
          oldDelegate.levels.isNotEmpty &&
          oldDelegate.levels.last != levels.last);
}

/// Pastille rouge clignotante (enregistrement actif).
class _RecordingDot extends StatefulWidget {
  const _RecordingDot();

  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c.drive(Tween(begin: 0.3, end: 1)),
      child: const Icon(Icons.fiber_manual_record,
          color: AppColors.error, size: 14),
    );
  }
}

/// Bouton rond de pièce jointe (cadeau / image / vocal) — même langage
/// visuel que la barre d'action du salon.
class _AttachAction extends StatelessWidget {
  const _AttachAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bg800,
        shape: BoxShape.circle,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            Feel.tap();
            onTap();
          },
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

/// Visionneuse d'image plein écran : fond noir, zoom/pan, tap pour
/// fermer (best practice — Hero depuis la bulle).
class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Hero(
            tag: 'dm-img-$url',
            child: InteractiveViewer(
              maxScale: 4,
              child: CachedNetworkImage(imageUrl: url),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bulle d'un message privé, selon le type et l'émetteur.
class _DmBubble extends StatelessWidget {
  const _DmBubble({required this.message});

  final DmMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromMe;

    final content = switch (message.type) {
      DmType.text => Text(message.text, style: AppTypography.body),
      DmType.gift => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.giftEmoji ?? '🎁',
              style: const TextStyle(fontSize: 26),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(message.text, style: AppTypography.body),
          ],
        ),
      DmType.voice => VoiceBubble(
          key: ValueKey('voice-${message.voiceUrl ?? message.id}'),
          url: message.voiceUrl,
          seconds: message.voiceSeconds ?? 0,
          mine: mine,
        ),
      DmType.image => GestureDetector(
          onTap: message.imageUrl == null
              ? null
              : () => Navigator.of(context).push(
                    PageRouteBuilder<void>(
                      opaque: false,
                      barrierColor: Colors.black,
                      pageBuilder: (_, _, _) =>
                          _ImageViewer(url: message.imageUrl!),
                    ),
                  ),
          child: Hero(
            tag: 'dm-img-${message.imageUrl}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: CachedNetworkImage(
                imageUrl: message.imageUrl ?? '',
                width: 180,
                height: 120,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    const SkeletonBox(width: 180, height: 120),
                errorWidget: (_, _, _) => Container(
                  width: 180,
                  height: 120,
                  color: AppColors.bg800,
                  child: const Icon(
                    Icons.image,
                    color: AppColors.textDisabled,
                  ),
                ),
              ),
            ),
          ),
        ),
    };

    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: mine ? null : AppColors.surface,
              gradient: mine
                  ? const LinearGradient(
                      colors: [Color(0xFF3A2F12), Color(0xFF4A3C16)],
                    )
                  : null,
              border: mine
                  ? Border.all(
                      color: AppColors.gold500.withValues(alpha: 0.5),
                      width: 0.6,
                    )
                  : null,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(AppRadius.lg),
                topEnd: const Radius.circular(AppRadius.lg),
                bottomStart: Radius.circular(mine ? AppRadius.lg : 4.0),
                bottomEnd: Radius.circular(mine ? 4.0 : AppRadius.lg),
              ),
            ),
            child: content,
          ),
          // Heure d'envoi sous la bulle (HH:mm), côté de l'émetteur.
          if (message.createdAt != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 2,
                start: AppSpacing.xs,
                end: AppSpacing.xs,
              ),
              child: Text(
                _bubbleStamp(context, message.createdAt!),
                style: AppTypography.overline
                    .copyWith(color: AppColors.textDisabled),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sépare visuellement les jours dans le fil (Aujourd'hui / Hier / date),
/// pastille centrée discrète — convention de toutes les messageries.
class _DaySeparator extends StatelessWidget {
  const _DaySeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSpacing.md,
      ),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bg900.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              _dayLabel(context, date),
              style: AppTypography.overline,
            ),
          ),
        ),
      ),
    );
  }
}

/// Estampille sous une bulle : heure seule si le message est
/// d'aujourd'hui, sinon « jour · heure » (« أمس · 14:30 », « 7 juin ·
/// 14:30 ») — une bulle ancienne reste toujours datée sans surcharger
/// les messages du jour.
String _bubbleStamp(BuildContext context, DateTime date) {
  final time = DateFormat.Hm().format(date);
  if (_sameDay(date, DateTime.now())) return time;
  return '${_dayLabel(context, date)} · $time';
}

/// Libellé de jour localisé (Aujourd'hui / Hier / date) — partagé par le
/// séparateur inline et le header flottant.
String _dayLabel(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final now = DateTime.now();
  if (_sameDay(date, now)) return l10n.chatToday;
  if (_sameDay(date, now.subtract(const Duration(days: 1)))) {
    return l10n.chatYesterday;
  }
  return date.year == now.year
      ? DateFormat.MMMMd(locale).format(date)
      : DateFormat.yMMMMd(locale).format(date);
}

/// Vrai si deux dates locales tombent le même jour calendaire.
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
