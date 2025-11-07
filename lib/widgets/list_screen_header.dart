import 'package:flutter/material.dart';

class ListScreenHeader extends StatelessWidget {
  final String title;
  final Widget searchField;
  final List<Widget> filterWidgets;
  final VoidCallback onCreateNew;
  final String createButtonLabel;

  const ListScreenHeader({
    super.key,
    required this.title,
    required this.searchField,
    this.filterWidgets = const [],
    required this.onCreateNew,
    this.createButtonLabel = 'CREATE NEW',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 24),
          // Search Prompt
          Text(
            'What are you looking for?',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          // Search and Filters Row
          Row(
            children: [
              // Search Input
              Expanded(
                flex: 3,
                child: searchField,
              ),
              ...filterWidgets.map((filter) => Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Expanded(flex: 2, child: filter),
                  )),
              const SizedBox(width: 12),
              // Search Button
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'SEARCH',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TableSectionHeader extends StatelessWidget {
  final String tableTitle;
  final VoidCallback onCreateNew;
  final String createButtonLabel;

  const TableSectionHeader({
    super.key,
    required this.tableTitle,
    required this.onCreateNew,
    this.createButtonLabel = 'CREATE NEW',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            tableTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
          ElevatedButton.icon(
            onPressed: onCreateNew,
            icon: const Icon(Icons.add, size: 18),
            label: Text(createButtonLabel),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

