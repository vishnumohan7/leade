import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../../models/user.dart';
import '../../models/business.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/crm_services.dart';
import '../../widgets/professional_grid_style.dart';
import 'counsellor_form_screen.dart';

class CounsellorListScreen extends StatefulWidget {
  const CounsellorListScreen({super.key});

  @override
  State<CounsellorListScreen> createState() => _CounsellorListScreenState();
}

class _CounsellorListScreenState extends State<CounsellorListScreen> {
  final AuthService _authService = AuthService();
  final BusinessService _businessService = BusinessService();
  final BranchService _branchService = BranchService();
  final TextEditingController _searchController = TextEditingController();
  PlutoGridStateManager? stateManager;
  String? _selectedBusinessId;
  String? _selectedBranchId;
  String? _selectedManagerId;
  List<AppUser> _allUsers = [];
  List<AppUser> _counsellors = [];

  @override
  void dispose() {
    _searchController.dispose();
    stateManager?.dispose();
    super.dispose();
  }

  List<AppUser> _filterCounsellors(List<AppUser> allUsers) {
    var counsellors = allUsers.where((user) => user.role == UserRole.counsellor).toList();
    
    if (_selectedBusinessId != null) {
      counsellors = counsellors.where((c) => c.businessId == _selectedBusinessId).toList();
    }
    
    if (_selectedBranchId != null) {
      counsellors = counsellors.where((c) => c.branchId == _selectedBranchId).toList();
    }
    
    if (_selectedManagerId != null) {
      counsellors = counsellors.where((c) => c.managerId == _selectedManagerId).toList();
    }
    
    return counsellors;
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
          final counsellorId = rendererContext.row.cells['actions']?.value as String?;
          if (counsellorId == null) return const SizedBox();
          final counsellor = _counsellors.firstWhere((c) => c.uid == counsellorId);
          return Container(
            alignment: Alignment.center,
            child: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => _showCounsellorActions(counsellor),
              tooltip: 'More options',
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          );
        },
      ),
    ];
  }

  List<PlutoRow> _buildRows(List<AppUser> counsellors) {
    return counsellors.map((counsellor) {
      return PlutoRow(
        cells: {
          'name': PlutoCell(value: counsellor.displayName ?? counsellor.email),
          'email': PlutoCell(value: counsellor.email),
          'role': PlutoCell(value: counsellor.role.displayName),
          'actions': PlutoCell(value: counsellor.uid),
        },
      );
    }).toList();
  }

  void _showCounsellorActions(AppUser counsellor) {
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
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(counsellor.displayName ?? counsellor.email),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email: ${counsellor.email}'),
                        Text('Role: ${counsellor.role.displayName}'),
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
    
    final counsellors = _filterCounsellors(_allUsers);
    _counsellors = counsellors;
    
    // Filter counsellors by search
    List<AppUser> filteredCounsellors = counsellors;
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      filteredCounsellors = counsellors.where((counsellor) {
        return (counsellor.displayName ?? counsellor.email).toLowerCase().contains(searchLower) ||
            counsellor.email.toLowerCase().contains(searchLower);
      }).toList();
    }
    
    stateManager!.removeAllRows();
    stateManager!.appendRows(_buildRows(filteredCounsellors));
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
            'Counsellors',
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
                    hintText: 'Search for counsellor name, email, etc',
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
                            _selectedManagerId = null;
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
                            _selectedManagerId = null;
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
                          _selectedManagerId = null;
                        });
                        _updateGridRows();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Manager Filter Dropdown
              Expanded(
                flex: 2,
                child: StreamBuilder<List<AppUser>>(
                  stream: _selectedBranchId != null
                      ? _authService.getManagersByBranch(_selectedBranchId!)
                      : Stream.value(<AppUser>[]),
                  builder: (context, managerSnapshot) {
                    if (managerSnapshot.hasData && managerSnapshot.data!.isNotEmpty) {
                      final managers = managerSnapshot.data!;
                      return DropdownButtonFormField<String>(
                        value: _selectedManagerId,
                        decoration: InputDecoration(
                          hintText: 'All Managers',
                          prefixIcon: Icon(Icons.person, color: Colors.grey[600], size: 20),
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
                            child: Text('All Managers'),
                          ),
                          ...managers.map((manager) {
                            return DropdownMenuItem(
                              value: manager.uid,
                              child: Text(manager.displayName ?? manager.email),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedManagerId = value;
                          });
                          _updateGridRows();
                        },
                      );
                    }
                    return DropdownButtonFormField<String>(
                      value: _selectedManagerId,
                      decoration: InputDecoration(
                        hintText: 'All Managers',
                        prefixIcon: Icon(Icons.person, color: Colors.grey[600], size: 20),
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
                          child: Text('All Managers'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedManagerId = value;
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
                          Icons.person_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No counsellors found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CounsellorFormScreen(
                                  businessId: _selectedBusinessId,
                                  branchId: _selectedBranchId,
                                  managerId: _selectedManagerId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create Counsellor'),
                        ),
                      ],
                    ),
                  );
                }

                final allUsers = snapshot.data!;
                _allUsers = allUsers;
                final counsellors = _filterCounsellors(allUsers);
                _counsellors = counsellors;
                
                // Filter counsellors by search
                List<AppUser> filteredCounsellors = counsellors;
                if (_searchController.text.isNotEmpty) {
                  final searchLower = _searchController.text.toLowerCase();
                  filteredCounsellors = counsellors.where((counsellor) {
                    return (counsellor.displayName ?? counsellor.email).toLowerCase().contains(searchLower) ||
                        counsellor.email.toLowerCase().contains(searchLower);
                  }).toList();
                }

                if (filteredCounsellors.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No counsellors found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CounsellorFormScreen(
                                  businessId: _selectedBusinessId,
                                  branchId: _selectedBranchId,
                                  managerId: _selectedManagerId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create Counsellor'),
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
                            'Counsellor Summary',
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
                                  builder: (context) => CounsellorFormScreen(
                                    businessId: _selectedBusinessId,
                                    branchId: _selectedBranchId,
                                    managerId: _selectedManagerId,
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
                                rows: _buildRows(filteredCounsellors),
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
                                  child: Text('No counsellors found'),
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
