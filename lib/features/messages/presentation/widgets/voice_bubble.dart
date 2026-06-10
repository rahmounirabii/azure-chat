import 'dart:async';

import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/theme/app_spacing.dart';
import 'package:azure_chat/core/theme/app_typography.dart';
import 'package:azure_chat/core/utils/feel.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Lecteur d'une **note vocale** dans une bulle de DM : bouton play/pause,
/// barre de progression seekable, durée. Lecture réelle (just_audio)
/// quand [url] est fourni ; sinon (démo mock) état décoratif statique.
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
  var _playing = false;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;

  Color get _accent => widget.mine ? AppColors.gold400 : AppColors.gold500;

  Future<void> _toggle() async {
    if (widget.url == null) return; // démo : pas de lecture.
    Feel.tap();
    final player = _player ??= AudioPlayer();
    if (_stateSub == null) {
      // Première lecture : charge la source et écoute la progression.
      try {
        _total = await player.setUrl(widget.url!) ?? Duration.zero;
      } on Exception {
        if (mounted) setState(() {});
        return;
      }
      _stateSub = player.playerStateStream.listen((s) {
        if (!mounted) return;
        setState(() => _playing = s.playing);
        if (s.processingState == ProcessingState.completed) {
          unawaited(player.seek(Duration.zero));
          unawaited(player.pause());
        }
      });
      player.positionStream.listen((p) {
        if (mounted) setState(() => _position = p);
      });
    }
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  @override
  void dispose() {
    unawaited(_stateSub?.cancel());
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
    final remaining = _playing
        ? total - _position
        : Duration(seconds: widget.seconds);

    return SizedBox(
      width: 200,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => unawaited(_toggle()),
            child: Icon(
              _playing ? Icons.pause_circle : Icons.play_circle,
              size: 32,
              color: _accent,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Barre de progression seekable (tap = chercher).
                LayoutBuilder(
                  builder: (context, c) => GestureDetector(
                    onTapDown: (d) {
                      final p = (d.localPosition.dx / c.maxWidth)
                          .clamp(0.0, 1.0);
                      unawaited(
                        _player?.seek(total * p),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: AppColors.outline,
                        color: _accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _fmt(remaining),
                  style: AppTypography.caption,
                ),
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
