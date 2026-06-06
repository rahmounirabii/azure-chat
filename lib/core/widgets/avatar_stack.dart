import 'package:azure_chat/core/theme/app_colors.dart';
import 'package:azure_chat/core/widgets/app_avatar.dart';
import 'package:azure_chat/features/room/domain/mini_user.dart';
import 'package:flutter/material.dart';

/// Pile d'avatars qui se chevauchent (participants d'un salon, fans…),
/// RTL-aware : la pile s'empile du côté début.
class AvatarStack extends StatelessWidget {
  /// Crée une pile d'avatars pour [users].
  const AvatarStack({
    required this.users,
    this.size = 24,
    this.maxVisible = 4,
    super.key,
  });

  /// Utilisateurs à afficher (tronqués à [maxVisible]).
  final List<MiniUser> users;

  /// Diamètre d'un avatar.
  final double size;

  /// Nombre maximal d'avatars visibles.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final visible = users.take(maxVisible).toList();
    final overlap = size * 0.6;
    final width = size + (visible.length - 1) * overlap;

    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            PositionedDirectional(
              start: i * overlap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bg900, width: 1.5),
                ),
                child: AppAvatar(
                  initials: visible[i].initials,
                  imageUrl: visible[i].avatarUrl,
                  size: size - 3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
