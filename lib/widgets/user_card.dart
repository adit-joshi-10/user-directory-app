import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';

/// A single directory entry, styled like a library index card:
/// a punched hole at the top, a colored alphabet tab on the right edge,
/// a serif name, and typewriter-mono data lines beneath.
class UserCard extends StatelessWidget {
  final User user;
  final VoidCallback onTap;

  const UserCard({
    super.key,
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final letter = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    final tabColor = tabColorForLetter(letter);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(3),
        child: InkWell(
          borderRadius: BorderRadius.circular(3),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: AppColors.divider),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Punched hole, top-left — like a real index card.
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.paper,
                      border: Border.all(color: AppColors.divider),
                    ),
                  ),
                ),
                // Alphabet tab, right edge.
                Positioned(
                  top: 12,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 34,
                    decoration: BoxDecoration(
                      color: tabColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(3),
                        bottomLeft: Radius.circular(3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(34, 16, 40, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.company.name,
                        style: TextStyle(
                          color: AppColors.brassDark,
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Divider(color: AppColors.divider, height: 1),
                      const SizedBox(height: 10),
                      _DataLine(icon: Icons.alternate_email, text: user.email),
                      const SizedBox(height: 4),
                      _DataLine(icon: Icons.call_outlined, text: user.phone),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DataLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DataLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTypography.monoMuted,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
