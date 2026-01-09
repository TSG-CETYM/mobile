import 'package:flutter/material.dart';
import 'dart:math';
class PaginationWidget extends StatelessWidget {
  final int totalItems;
  final int itemsPerPage;
  final int currentPage;
  final Function(int page) onPageChanged;
  final Color? activePageColor;
  final Color? inactivePageColor;
  final Color? iconColor;
  final Color? textColor;
  final Color?
      activeTextColor;
  final Color? borderColor;
  final double buttonHeight;
  final double buttonWidth;
  final double fontSize;
  final int maxVisiblePages;
  const PaginationWidget({
    super.key,
    required this.totalItems,
    required this.itemsPerPage,
    required this.currentPage,
    required this.onPageChanged,
    this.activePageColor,
    this.inactivePageColor,
    this.iconColor,
    this.textColor,
    this.activeTextColor,
    this.borderColor,
    this.buttonHeight = 40.0,
    this.buttonWidth = 40.0,
    this.fontSize = 16.0,
    this.maxVisiblePages = 5,
  })  : assert(totalItems >= 0),
        assert(itemsPerPage > 0),
        assert(currentPage >= 1),
        assert(maxVisiblePages > 0);
  @override
  Widget build(BuildContext context) {
    final int totalPages = (totalItems / itemsPerPage).ceil();
    final int effectiveTotalPages = totalItems == 0
        ? 1
        : totalPages;
    if (totalItems > 0 && currentPage > effectiveTotalPages) {
    }
    if (effectiveTotalPages <= 0 && totalItems == 0) {
      return const SizedBox.shrink();
    }
    if (effectiveTotalPages == 1 && totalItems > 0) {
      return _buildPageButton(context, 1,
          isActive: true, totalPages: effectiveTotalPages);
    }
    final bColor = borderColor ?? Colors.grey.shade400;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: bColor, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7.5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIconButton(
              context,
              Icons.chevron_left,
              currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
              isEnabled: currentPage > 1,
            ),
            ..._buildPageNumbers(context, effectiveTotalPages),
            _buildIconButton(
              context,
              Icons.chevron_right,
              currentPage < effectiveTotalPages
                  ? () => onPageChanged(currentPage + 1)
                  : null,
              isEnabled: currentPage < effectiveTotalPages,
            ),
          ],
        ),
      ),
    );
  }
  List<Widget> _buildPageNumbers(BuildContext context, int totalPages) {
    List<Widget> pageNumbers = [];
    if (totalPages <= 0) return pageNumbers;
    int startPage;
    int endPage;
    if (totalPages <= maxVisiblePages) {
      startPage = 1;
      endPage = totalPages;
    } else {
      int maxPagesBeforeCurrent = (maxVisiblePages / 2).floor();
      int maxPagesAfterCurrent = maxVisiblePages - maxPagesBeforeCurrent - 1;
      if (currentPage <= maxPagesBeforeCurrent) {
        startPage = 1;
        endPage = maxVisiblePages;
      } else if (currentPage + maxPagesAfterCurrent >= totalPages) {
        startPage = totalPages - maxVisiblePages + 1;
        endPage = totalPages;
      } else {
        startPage = currentPage - maxPagesBeforeCurrent;
        endPage = currentPage + maxPagesAfterCurrent;
      }
    }
    startPage = max(1, startPage);
    endPage = min(totalPages, endPage);
    if (endPage - startPage + 1 < maxVisiblePages && startPage == 1) {
      endPage = min(totalPages, startPage + maxVisiblePages - 1);
    }
    if (endPage - startPage + 1 < maxVisiblePages && endPage == totalPages) {
      startPage = max(1, endPage - maxVisiblePages + 1);
    }
    for (int i = startPage; i <= endPage; i++) {
      pageNumbers.add(_buildPageButton(context, i,
          isActive: i == currentPage, totalPages: totalPages));
    }
    return pageNumbers;
  }
  Widget _buildPageButton(BuildContext context, int pageNumber,
      {bool isActive = false, required int totalPages}) {
    final activeBgColor = activePageColor ?? Theme.of(context).primaryColor;
    final inactiveBgColor = inactivePageColor ?? Colors.white;
    final Color defaultActiveTextColor =
        (activeBgColor.computeLuminance() > 0.5) ? Colors.black : Colors.white;
    final Color currentActiveTextColor =
        activeTextColor ?? defaultActiveTextColor;
    final Color currentInactiveTextColor =
        textColor ?? Theme.of(context).primaryColorDark;
    final bColor = borderColor ?? Colors.grey.shade400;
    return InkWell(
      onTap: () {
        if (pageNumber >= 1 && pageNumber <= totalPages) {
          onPageChanged(pageNumber);
        }
      },
      child: Container(
        height: buttonHeight,
        width: buttonWidth,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? activeBgColor : inactiveBgColor,
          border: Border.all(color: bColor, width: 0.5),
        ),
        child: Text(
          '$pageNumber',
          style: TextStyle(
            color: isActive ? currentActiveTextColor : currentInactiveTextColor,
            fontSize: fontSize,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
  Widget _buildIconButton(
      BuildContext context, IconData icon, VoidCallback? onPressed,
      {bool isEnabled = true}) {
    final bColor = borderColor ?? Colors.grey.shade400;
    final iColor = iconColor ?? Theme.of(context).primaryColor;
    return InkWell(
      onTap: isEnabled ? onPressed : null,
      child: Container(
        height: buttonHeight,
        width: buttonWidth,
        decoration: BoxDecoration(
          color: inactivePageColor ?? Colors.white,
          border: Border.all(color: bColor, width: 0.5),
        ),
        child: Icon(
          icon,
          color: isEnabled ? iColor : Colors.grey.shade400,
          size: fontSize + 4,
        ),
      ),
    );
  }
}
