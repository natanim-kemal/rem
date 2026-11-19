import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FilterChips extends StatelessWidget {
  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  const FilterChips({
    super.key,
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  IconData? _getIcon(String filter) {
    switch (filter.toLowerCase()) {
      case 'unread':
        return CupertinoIcons.circle;
      case 'links':
        return CupertinoIcons.link;
      case 'images':
        return CupertinoIcons.photo;
      case 'videos':
        return CupertinoIcons.play_circle;
      case 'books':
        return CupertinoIcons.book;
      case 'notes':
        return CupertinoIcons.doc_text;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == selected;
          final icon = _getIcon(filter);

          return GestureDetector(
            onTap: () => onSelected(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? context.primaryFill
                    : context.surfaceElevated,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected ? context.primaryFill : context.divider,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        color: context.accentText,
                        shape: BoxShape.circle,
                      ),
                    )
                  else if (icon != null) ...[
                    Icon(icon, size: 16, color: context.textSecondary),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    filter,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? context.onPrimaryFill
                          : context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
