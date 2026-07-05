import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A catalog-style lookup field — monospace, like a librarian's index
/// search slip, rather than a generic rounded pill search box.
class SearchBarWidget extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const SearchBarWidget({
    super.key,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(2),
        ),
        child: TextField(
          onChanged: onChanged,
          style: AppTypography.mono,
          decoration: InputDecoration(
            hintText: 'look up by name or email…',
            hintStyle: AppTypography.monoMuted,
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: AppColors.brassDark,
            ),
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          ),
        ),
      ),
    );
  }
}
