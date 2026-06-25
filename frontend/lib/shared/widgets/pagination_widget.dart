import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const PaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    List<Widget> pageButtons = [];

    // Logic to show ellipsis if there are many pages
    const int maxVisible = 6;
    
    for (int i = 1; i <= totalPages; i++) {
      if (totalPages > maxVisible + 2) {
        if (i != 1 && i != totalPages) {
          if (i < currentPage - 2 || i > currentPage + 2) {
            if (i == currentPage - 3 || i == currentPage + 3) {
              pageButtons.add(const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...', style: TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
              ));
            }
            continue;
          }
        }
      }

      bool isSelected = currentPage == i;
      pageButtons.add(
        GestureDetector(
          onTap: () => onPageChanged(i),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppTheme.greenHighlight : Colors.grey[200],
              border: isSelected ? null : Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              i.toString(),
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.darkBrown,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (currentPage > 1)
            GestureDetector(
              onTap: () => onPageChanged(currentPage - 1),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Text('«', style: TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
          ...pageButtons,
          if (currentPage < totalPages)
            GestureDetector(
              onTap: () => onPageChanged(currentPage + 1),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Text('»', style: TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
        ],
      ),
    );
  }
}
