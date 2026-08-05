import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';

enum FilterTabStyle {
  /// Adaptive chips that work on light and dark scaffolds.
  chipsOnDark,

  /// High-contrast pill (selected fill uses surface-inverse).
  invertedPill,
}

class FilterTabs extends StatelessWidget {
  const FilterTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.style = FilterTabStyle.chipsOnDark,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final FilterTabStyle style;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: List.generate(labels.length, (i) {
        final selected = i == selectedIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 8),
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 36,
                alignment: Alignment.center,
                decoration: _decoration(palette, selected),
                child: Text(
                  labels[i],
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textColor(palette, selected),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Color _textColor(AppPalette palette, bool selected) {
    switch (style) {
      case FilterTabStyle.chipsOnDark:
        return selected ? AppColors.accent : palette.chipText;
      case FilterTabStyle.invertedPill:
        return selected ? palette.background : palette.textMuted;
    }
  }

  BoxDecoration _decoration(AppPalette palette, bool selected) {
    switch (style) {
      case FilterTabStyle.chipsOnDark:
        return BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: palette.isDark ? 0.18 : 0.12)
              : palette.chipFill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected ? AppColors.accent : palette.border,
            width: selected ? 1.5 : 1,
          ),
        );
      case FilterTabStyle.invertedPill:
        return BoxDecoration(
          color: selected ? palette.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected ? palette.textPrimary : palette.border,
          ),
        );
    }
  }
}
