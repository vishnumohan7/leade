import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../../models/user.dart';
import '../../models/business.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/crm_services.dart';
import '../../widgets/professional_grid_style.dart';
import 'manager_form_screen.dart';

class ManagerListScreen extends StatefulWidget {
  const ManagerListScreen({super.key});

  @override
  State<ManagerListScreen> createState() => _ManagerListScreenState();
}

class _ManagerListScreenState extends State<ManagerListScreen> {
  final AuthService _authService = AuthService();
  final BusinessService _businessService = BusinessService();
  final BranchService _branchService = BranchService();
  final TextEditingController _searchController = TextEditingController();
  PlutoGridStateManager? stateManager;
  String? _selectedBusinessId;
  String? _selectedBranchId;
  List<AppUser> _allUsers = [];
  List<AppUser> _managers = [];

  @override
  void dispose() {
    _searchController.dispose();
    stateManager?.dispose();
    super.dispose();
  }

  List<AppUser> _filterManagers(List<AppUser> allUsers) {
    var managers = allUsers.where((user) => user.role == UserRole.manager).toList();
    
    if (_selectedBusinessId != null) {
      managers = managers.where((m) => m.businessId == _selectedBusinessId).toList();
    }
    
    if (_selectedBranchId != null) {
      managers = managers.where((m) => m.branchId == _selectedBranchId).toList();
    }
    
    return managers;
  }

  List<PlutoColumn> _buildColumns() {
    return [
      PlutoColumn(
        title: 'Name',
        field: 'name',
        type: PlutoColumnType.text(),
        width: 200,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Email',
        field: 'email',
        type: PlutoColumnType.text(),
        width: 250,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Role',
        field: 'role',
        type: PlutoColumnType.text(),
        width: 120,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Actions',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 120,
        enableEditingMode: false,
        enableSorting: false,
        enableFilterMenuItem: false,
        enableContextMenu: false,
        renderer: (rendererContext) {
          final managerId = rendererContext.row.cells['actions']?.value as String?;
          if (managerId == null) return const SizedBox();
          final manager = _managers.firstWhere((m) => m.uid == managerId);
          return Container(
            alignment: Alignment.center,
            child: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => _showManagerActions(manager),
              tooltip: 'More options',
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          );
        },
      ),
    ];
  }

  List<PlutoRow> _buildRows(List<AppUser> managers) {
    return managers.map((manager) {
      return PlutoRow(
        cells: {
          'name': PlutoCell(value: manager.displayName ?? manager.email),
          'email': PlutoCell(value: manager.email),
          'role': PlutoCell(value: manager.role.displayName),
          'actions': PlutoCell(value: manager.uid),
        },
      );
    }).toList();
  }

  void _showManagerActions(AppUser manager) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                // Show manager details dialog
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(manager.displayName ?? manager.email),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email: ${manager.email}'),
                        Text('Role: ${manager.role.displayName}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _updateGridRows() {
    if (stateManager == null || _allUsers.isEmpty) return;
    
    final managers = _filterManagers(_allUsers);
    _managers = managers;
    
    // Filter managers by search
    List<AppUser> filteredManagers = managers;
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      filteredManagers = managers.where((manager) {
        return (manager.displayName ?? manager.email).toLowerCase().contains(searchLower) ||
            manager.email.toLowerCase().contains(searchLower);
      }).toList();
    }
    
    stateManager!.removeAllRows();
    stateManager!.appendRows(_buildRows(filteredManagers));
  }

  Widget _buildHeader() {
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
          const Text(
            'Managers',
            style: TextStyle(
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
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search for manager name, email, etc',
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 20, color: Colors.grey[600]),
                            onPressed: () {
                              _searchController.clear();
                              _updateGridRows();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (_) => _updateGridRows(),
                ),
              ),
              const SizedBox(width: 12),
              // Business Filter Dropdown
              Expanded(
                flex: 2,
                child: StreamBuilder<List<Business>>(
                  stream: _businessService.getBusinesses(),
                  builder: (context, businessSnapshot) {
                    if (businessSnapshot.hasData && businessSnapshot.data!.isNotEmpty) {
                      final businesses = businessSnapshot.data!;
                      return DropdownButtonFormField<String>(
                        value: _selectedBusinessId,
                        decoration: InputDecoration(
                          hintText: 'All Businesses',
                          prefixIcon: Icon(Icons.business, color: Colors.grey[600], size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF212121),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Businesses'),
                          ),
                          ...businesses.map((business) {
                            return DropdownMenuItem(
                              value: business.id,
                              child: Text(business.name),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedBusinessId = value;
                            _selectedBranchId = null;
                          });
                          _updateGridRows();
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Branch Filter Dropdown
              Expanded(
                flex: 2,
                child: StreamBuilder<List<Branch>>(
                  stream: _branchService.getBranches(
                    businessId: _selectedBusinessId,
                  ),
                  builder: (context, branchSnapshot) {
                    if (branchSnapshot.hasData && branchSnapshot.data!.isNotEmpty) {
                      final branches = branchSnapshot.data!;
                      return DropdownButtonFormField<String>(
                        value: _selectedBranchId,
                        decoration: InputDecoration(
                          hintText: 'All Branches',
                          prefixIcon: Icon(Icons.account_tree, color: Colors.grey[600], size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF212121),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Branches'),
                          ),
                          ...branches.map((branch) {
                            return DropdownMenuItem(
                              value: branch.id,
                              child: Text(branch.name),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedBranchId = value;
                          });
                          _updateGridRows();
                        },
                      );
                    }
                    return DropdownButtonFormField<String>(
                      value: _selectedBranchId,
                      decoration: InputDecoration(
                        hintText: 'All Branches',
                        prefixIcon: Icon(Icons.account_tree, color: Colors.grey[600], size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF212121),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: null,
                          child: Text('All Branches'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedBranchId = value;
                        });
                        _updateGridRows();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Search Button
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: () {
                    _updateGridRows();
                  },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header Section (always visible)
          _buildHeader(),
          // Data Section (StreamBuilder)
          Expanded(
            child: StreamBuilder<List<AppUser>>(
              stream: _authService.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No managers found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ManagerFormScreen(
                                  businessId: _selectedBusinessId,
                                  branchId: _selectedBranchId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create Manager'),
                        ),
                      ],
                    ),
                  );
                }

                final allUsers = snapshot.data!;
                _allUsers = allUsers;
                final managers = _filterManagers(allUsers);
                _managers = managers;
                
                // Filter managers by search
                List<AppUser> filteredManagers = managers;
                if (_searchController.text.isNotEmpty) {
                  final searchLower = _searchController.text.toLowerCase();
                  filteredManagers = managers.where((manager) {
                    return (manager.displayName ?? manager.email).toLowerCase().contains(searchLower) ||
                        manager.email.toLowerCase().contains(searchLower);
                  }).toList();
                }

                if (filteredManagers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No managers found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ManagerFormScreen(
                                  businessId: _selectedBusinessId,
                                  branchId: _selectedBranchId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create Manager'),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Table Title and Controls
                    Container(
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
                          const Text(
                            'Manager Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212121),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ManagerFormScreen(
                                    businessId: _selectedBusinessId,
                                    branchId: _selectedBranchId,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('CREATE NEW'),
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
                    ),
                    // Data Grid
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: Colors.grey[200]!,
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox.expand(
                              child: PlutoGrid(
                                columns: _buildColumns(),
                                rows: _buildRows(filteredManagers),
                                onLoaded: (PlutoGridOnLoadedEvent event) {
                                  stateManager = event.stateManager;
                                  stateManager!.setShowColumnFilter(true);
                                  stateManager!.setSelectingMode(PlutoGridSelectingMode.row);
                                  // Initialize grid rows
                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    _updateGridRows();
                                  });
                                },
                                configuration: ProfessionalGridStyle.getConfiguration(),
                                noRowsWidget: const Center(
                                  child: Text('No managers found'),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
