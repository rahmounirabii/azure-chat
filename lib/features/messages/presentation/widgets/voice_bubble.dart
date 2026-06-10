import 'dart:async';
import 'dart:math';

import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Lecteur d'une **note vocale** dans une bulle de DM, façon messagerie
/// pro : bouton play/pause + **mini-waveform** (la portion jouée se
/// colore en or, tap = chercher) + durée. Lecture réelle (just_audio)
/// quand [url] est fourni ; sinon (démo) waveform décoratif statique.
class VoiceBubble extends StatefulWidget {
  /// Crée le lecteur.
  const VoiceBubble({
    required this.url,
    required this.seconds,
    required this.mine,
    super.key,
  });

  /// URL du fichier audio (`null` en démo → pas de lecture réelle).
  final String? url;

  /// Durée annoncée (secondes).
  final int seconds;

  /// Message envoyé par moi (teinte la barre).
  final bool mine;

  @override
  State<VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<VoiceBubble> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  var _playing = false;
  // Vrai uniquement quand l'utilisateur a tapé play et qu'on attend le
  // démarrage : le pré-buffer en arrière-plan ne montre AUCUN spinner.
  var _wantPlay = false;
  var _prepared = false;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;

  /// Empreinte stable du message → waveform reproductible (mêmes barres
  /// pour les deux interlocuteurs). À défaut d'échantillons décodés,
  /// c'est le procédé standard des messageries.
  late final List<double> _bars = _generateBars(
    widget.url?.hashCode ?? widget.seconds * 7919,
  );

  Color get _accent => widget.mine ? AppColors.gold400 : AppColors.gold500;

  @override
  void initState() {
    super.initState();
    // Pré-bufferisation dès l'affichage (comme WhatsApp pré-télécharge) :
    // au tap, le son démarre sans attente. Cache disque → replays
    // instantanés.
    if (widget.url != null) unawaited(_prepare());
  }

  @override
  void didUpdateWidget(VoiceBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Défense : si l'état est réutilisé pour une autre note (URL
    // différente), on repart d'un lecteur neuf sur la bonne source.
    if (oldWidget.url != widget.url) {
      unawaited(_stateSub?.cancel());
      unawaited(_posSub?.cancel());
      unawaited(_player?.dispose());
      _player = null;
      _stateSub = null;
      _posSub = null;
      _prepared = false;
      _playing = false;
      _wantPlay = false;
      _position = Duration.zero;
      _total = Duration.zero;
      if (widget.url != null) unawaited(_prepare());
    }
  }

  /// Prépare la source : cache disque + buffering anticipé. Idempotent.
  Future<void> _prepare() async {
    if (_prepared || widget.url == null) return;
    _prepared = true;
    final player = _player ??= AudioPlayer();
    _stateSub = player.playerStateStream.listen((s) {
      if (!mounted) return;
      setState(() {
        _playing = s.playing;
        // Dès que ça joue, on n'attend plus.
        if (s.playing) _wantPlay = false;
      });
      if (s.processingState == ProcessingState.completed) {
        _wantPlay = false;
        unawaited(player.seek(Duration.zero));
        unawaited(player.pause());
      }
    });
    _posSub = player.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    try {
      // setUrl pré-bufferise (preload par défaut) dès l'affichage : au
      // tap, play() démarre sans attente. (Le cache disque via
      // LockCachingAudioSource cassait la lecture — écarté.)
      _total = await player.setUrl(widget.url!) ?? Duration.zero;
      if (mounted) setState(() {});
    } on Exception {
      _prepared = false; // réessayable au prochain tap.
      if (mounted) setState(() {});
    }
  }

  static List<double> _generateBars(int seed) {
    final random = Random(seed);
    // Profil naturel : montée, corps dense, descente.
    return List<double>.generate(26, (i) {
      final envelope = sin((i / 25) * pi); // 0 aux bords, 1 au centre.
      return (0.25 + random.nextDouble() * 0.75) *
          (0.45 + envelope * 0.55);
    });
  }

  Future<void> _toggle() async {
    if (widget.url == null) return; // démo : pas de lecture.
    Feel.tap();
    if (_player?.playing ?? false) {
      setState(() => _wantPlay = false);
      await _player!.pause();
      return;
    }
    // Lecture demandée : spinner seulement maintenant (pas au pré-buffer).
    setState(() => _wantPlay = true);
    if (!_prepared) await _prepare(); // au cas où le pré-buffer a échoué.
    final player = _player;
    if (player == null) {
      if (mounted) setState(() => _wantPlay = false);
      return;
    }
    await player.play();
  }

  @override
  void dispose() {
    unawaited(_stateSub?.cancel());
    unawaited(_posSub?.cancel());
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _total.inMilliseconds > 0
        ? _total
        : Duration(seconds: widget.seconds);
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final shown = _playing
        ? total - _position
        : Duration(seconds: widget.seconds);

    return SizedBox(
      width: 220,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bouton play/pause en pastille or.
          GestureDetector(
            onTap: () => unawaited(_toggle()),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: _wantPlay && !_playing
                  ? Padding(
                      padding: const EdgeInsetsDirectional.all(10),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _accent,
                      ),
                    )
                  : Icon(
                      _playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: _accent,
                      size: 26,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Waveform seekable : la portion jouée est en or.
                SizedBox(
                  height: 28,
                  child: LayoutBuilder(
                    builder: (context, c) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) {
                        final p = (d.localPosition.dx / c.maxWidth)
                            .clamp(0.0, 1.0);
                        unawaited(_player?.seek(total * p));
                      },
                      child: CustomPaint(
                        size: Size(c.maxWidth, 28),
                        painter: _WaveformPainter(
                          bars: _bars,
                          progress: progress,
                          played: _accent,
                          // Barres non jouées : on reste dans la
                          // famille de couleur de la bulle. Sur la
                          // bulle envoyée (chaude/or), un or atténué —
                          // jamais le gris-bleu du thème qui jurait.
                          remaining: widget.mine
                              ? _accent.withValues(alpha: 0.30)
                              : AppColors.outline,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(_fmt(shown), style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// Waveform statique d'une note vocale : barres arrondies, partie jouée
/// colorée, reste atténué (façon WhatsApp/Telegram).
class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.bars,
    required this.progress,
    required this.played,
    required this.remaining,
  });

  final List<double> bars;
  final double progress;
  final Color played;
  final Color remaining;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / bars.length;
    final barW = (step * 0.5).clamp(2.0, 4.0);
    final mid = size.height / 2;
    final playedCount = (bars.length * progress).round();
    for (var i = 0; i < bars.length; i++) {
      final h = (bars[i] * size.height).clamp(4.0, size.height);
      final x = i * step + step / 2;
      final paint = Paint()
        ..color = i < playedCount ? played : remaining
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
  bool shouldRepaint(_WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
