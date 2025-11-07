import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';

class ProfessionalGridStyle {
  static PlutoGridStyleConfig getStyleConfig() {
    return PlutoGridStyleConfig(
      gridBackgroundColor: Colors.white,
      rowColor: Colors.white,
      evenRowColor: const Color(0xFFF8F9FA),
      activatedColor: Colors.blue.shade50,
      activatedBorderColor: Colors.blue.shade300,
      inactivatedBorderColor: Colors.grey[300]!,
      borderColor: const Color(0xFFE0E0E0),
      cellTextStyle: const TextStyle(
        fontSize: 14,
        color: Color(0xFF424242),
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      columnTextStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF212121),
        letterSpacing: 0.2,
      ),
      iconColor: Colors.blue.shade700,
      menuBackgroundColor: Colors.white,
      checkedColor: Colors.blue.shade700,
      gridBorderRadius: BorderRadius.zero,
      columnHeight: 52,
      rowHeight: 60,
    );
  }

  static PlutoGridConfiguration getConfiguration() {
    return PlutoGridConfiguration(
      columnSize: const PlutoGridColumnSizeConfig(
        autoSizeMode: PlutoAutoSizeMode.scale,
      ),
      style: getStyleConfig(),
      columnFilter: PlutoGridColumnFilterConfig(
        filters: const [
          ...FilterHelper.defaultFilters,
        ],
        resolveDefaultColumnFilter: (column, resolver) {
          return resolver<PlutoFilterTypeContains>() as PlutoFilterType;
        },
      ),
      scrollbar: const PlutoGridScrollbarConfig(
        isAlwaysShown: false,
      ),
    );
  }
}

