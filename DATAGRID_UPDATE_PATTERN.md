# Professional DataGrid Update Pattern
# This file documents the pattern for updating all list screens

# 1. Add imports:
# import '../../widgets/professional_data_grid_theme.dart';
# import '../../widgets/data_grid_helpers.dart';

# 2. Replace SfDataGridTheme with ProfessionalDataGridTheme:
# OLD: SfDataGridTheme(data: SfDataGridThemeData(...), child: SfDataGrid(...))
# NEW: ProfessionalDataGridTheme(context: context, child: SfDataGrid(...))

# 3. Update SfDataGrid properties:
# - gridLinesVisibility: GridLinesVisibility.horizontal (instead of both)
# - Add: headerRowHeight: 50, rowHeight: 56

# 4. Update column headers to use DataGridHelpers.buildHeader() or buildHeaderWithoutIcon()

# 5. Update buildRow() method:
# - Add alternating row colors
# - Use DataGridHelpers.buildCell() and buildActionCell()

# Pattern for buildRow():
# @override
# DataGridRowAdapter buildRow(DataGridRow row) {
#   final int rowIndex = _dataGridRows.indexOf(row);
#   final bool isEvenRow = rowIndex % 2 == 0;
#   final theme = Theme.of(context);
#   final isDark = theme.brightness == Brightness.dark;
#   
#   return DataGridRowAdapter(
#     color: isEvenRow
#         ? (isDark ? Colors.grey[900] : Colors.grey[50])
#         : (isDark ? Colors.grey[800] : Colors.white),
#     cells: row.getCells().map<Widget>((dataGridCell) {
#       if (dataGridCell.columnName == 'actions') {
#         return DataGridHelpers.buildActionCell(() { ... }, context);
#       }
#       return DataGridHelpers.buildCell(dataGridCell.value.toString(), context);
#     }).toList(),
#   );
# }

