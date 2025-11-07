import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../models/lead.dart';
import '../models/business.dart';
import '../models/branch.dart';
import '../models/user.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/crm_services.dart';
import '../widgets/professional_grid_style.dart';
import 'lead_form_screen.dart';

class LeadsListScreen extends StatefulWidget {
  const LeadsListScreen({super.key});

  @override
  State<LeadsListScreen> createState() => _LeadsListScreenState();
}

class _LeadsListScreenState extends State<LeadsListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final BusinessService _businessService = BusinessService();
  final BranchService _branchService = BranchService();
  final TextEditingController _searchController = TextEditingController();
  PlutoGridStateManager? stateManager;
  LeadStatus? _selectedStatus;
  List<Lead> _leads = [];
  
  // Lookup maps for related data
  Map<String, Business> _businessMap = {};
  Map<String, Branch> _branchMap = {};
  Map<String, AppUser> _managerMap = {};
  Map<String, AppUser> _counsellorMap = {};

  @override
  void dispose() {
    _searchController.dispose();
    stateManager?.dispose();
    super.dispose();
  }

  Stream<List<Lead>> _getLeadsStream() {
    if (_searchController.text.isNotEmpty) {
      return _firestoreService.searchLeads(_searchController.text);
    } else if (_selectedStatus != null) {
      return _firestoreService.getLeadsByStatus(_selectedStatus!);
    } else {
      return _firestoreService.getLeads();
    }
  }

  Color _getStatusColor(LeadStatus status) {
    switch (status) {
      case LeadStatus.newLead:
        return Colors.blue;
      case LeadStatus.contacted:
        return Colors.orange;
      case LeadStatus.qualified:
        return Colors.purple;
      case LeadStatus.proposal:
        return Colors.indigo;
      case LeadStatus.negotiation:
        return Colors.amber;
      case LeadStatus.won:
        return Colors.green;
      case LeadStatus.lost:
        return Colors.red;
    }
  }

  List<PlutoColumn> _buildColumns() {
    return [
      PlutoColumn(
        title: 'Name',
        field: 'name',
        type: PlutoColumnType.text(),
        width: 180,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Company',
        field: 'company',
        type: PlutoColumnType.text(),
        width: 180,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Email',
        field: 'email',
        type: PlutoColumnType.text(),
        width: 200,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Phone',
        field: 'phone',
        type: PlutoColumnType.text(),
        width: 150,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Business',
        field: 'business',
        type: PlutoColumnType.text(),
        width: 150,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Branch',
        field: 'branch',
        type: PlutoColumnType.text(),
        width: 150,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Manager',
        field: 'manager',
        type: PlutoColumnType.text(),
        width: 180,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Counsellor',
        field: 'counsellor',
        type: PlutoColumnType.text(),
        width: 180,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Status',
        field: 'status',
        type: PlutoColumnType.text(),
        width: 150,
        enableEditingMode: false,
        renderer: (rendererContext) {
          final statusValue = rendererContext.row.cells['status']?.value;
          if (statusValue == null || !(statusValue is LeadStatus)) return const SizedBox();
          final status = statusValue;
          final color = _getStatusColor(status);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status.displayName,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Value',
        field: 'value',
        type: PlutoColumnType.text(),
        width: 120,
        enableEditingMode: false,
        renderer: (rendererContext) {
          final value = rendererContext.row.cells['value']?.value;
          return Container(
            padding: const EdgeInsets.all(8.0),
            alignment: Alignment.centerRight,
            child: value != null && value is double
                ? Text(
                    '\$${value.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  )
                : const Text('N/A'),
          );
        },
      ),
    ];
  }

  List<PlutoRow> _buildRows(List<Lead> leads) {
    return leads.map((lead) {
      final business = lead.businessId != null ? _businessMap[lead.businessId] : null;
      final branch = lead.branchId != null ? _branchMap[lead.branchId] : null;
      final manager = lead.managerId != null ? _managerMap[lead.managerId] : null;
      final counsellor = lead.counsellorId != null ? _counsellorMap[lead.counsellorId] : null;
      
      return PlutoRow(
        cells: {
          'name': PlutoCell(value: lead.name),
          'company': PlutoCell(value: lead.company),
          'email': PlutoCell(value: lead.email),
          'phone': PlutoCell(value: lead.phone),
          'business': PlutoCell(value: business?.name ?? 'N/A'),
          'branch': PlutoCell(value: branch?.name ?? 'N/A'),
          'manager': PlutoCell(value: manager != null ? (manager.displayName ?? manager.email) : 'N/A'),
          'counsellor': PlutoCell(value: counsellor != null ? (counsellor.displayName ?? counsellor.email) : 'N/A'),
          'status': PlutoCell(value: lead.status),
          'value': PlutoCell(value: lead.estimatedValue),
        },
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: StreamBuilder<List<Lead>>(
        stream: _getLeadsStream(),
        builder: (context, leadsSnapshot) {
          return StreamBuilder<List<Business>>(
            stream: _businessService.getBusinesses(),
            builder: (context, businessSnapshot) {
              return StreamBuilder<List<Branch>>(
                stream: _branchService.getBranches(),
                builder: (context, branchSnapshot) {
                  return StreamBuilder<List<AppUser>>(
                    stream: _authService.getAllUsers(),
                    builder: (context, usersSnapshot) {
                      // Populate lookup maps
                      if (businessSnapshot.hasData) {
                        _businessMap = {
                          for (var business in businessSnapshot.data!)
                            business.id!: business
                        };
                      }
                      if (branchSnapshot.hasData) {
                        _branchMap = {
                          for (var branch in branchSnapshot.data!)
                            branch.id!: branch
                        };
                      }
                      if (usersSnapshot.hasData) {
                        final managers = usersSnapshot.data!
                            .where((u) => u.role == UserRole.manager)
                            .toList();
                        final counsellors = usersSnapshot.data!
                            .where((u) => u.role == UserRole.counsellor)
                            .toList();
                        _managerMap = {for (var m in managers) m.uid: m};
                        _counsellorMap = {for (var c in counsellors) c.uid: c};
                      }

                      if (leadsSnapshot.connectionState == ConnectionState.waiting ||
                          businessSnapshot.connectionState == ConnectionState.waiting ||
                          branchSnapshot.connectionState == ConnectionState.waiting ||
                          usersSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (leadsSnapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 64, color: Colors.red),
                              const SizedBox(height: 16),
                              Text('Error: ${leadsSnapshot.error}'),
                            ],
                          ),
                        );
                      }

                      if (!leadsSnapshot.hasData || leadsSnapshot.data!.isEmpty) {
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
                              Text(
                                'No leads found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      _leads = leadsSnapshot.data!;
                      
                      // Filter leads by search
                      List<Lead> filteredLeads = _leads;
                      if (_searchController.text.isNotEmpty) {
                        final searchLower = _searchController.text.toLowerCase();
                        filteredLeads = _leads.where((lead) {
                          return lead.name.toLowerCase().contains(searchLower) ||
                              lead.email.toLowerCase().contains(searchLower) ||
                              lead.phone.toLowerCase().contains(searchLower) ||
                              lead.company.toLowerCase().contains(searchLower) ||
                              (lead.title?.toLowerCase().contains(searchLower) ?? false);
                        }).toList();
                      }

                      return Column(
                        children: [
                          // Search and Filter Section
                          Container(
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
                                  'Leads',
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
                                          hintText: 'Search for lead name, email, phone, company, etc',
                                          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                                          suffixIcon: _searchController.text.isNotEmpty
                                              ? IconButton(
                                                  icon: Icon(Icons.clear, size: 20, color: Colors.grey[600]),
                                                  onPressed: () {
                                                    _searchController.clear();
                                                    setState(() {});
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
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Search Button
                                    SizedBox(
                                      width: 120,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {});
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
                                const SizedBox(height: 16),
                                // Status Filter Chips
                                SizedBox(
                                  height: 40,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: [
                                      _buildStatusChip(null, 'All'),
                                      ...LeadStatus.values.map(
                                        (status) => _buildStatusChip(status, status.displayName),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Table Section
                          Expanded(
                            child: Column(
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
                                        'Lead Summary',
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
                                              builder: (context) => const LeadFormScreen(),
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
                                            rows: _buildRows(filteredLeads),
                                            onLoaded: (PlutoGridOnLoadedEvent event) {
                                              stateManager = event.stateManager;
                                              stateManager!.setShowColumnFilter(true);
                                              stateManager!.setSelectingMode(PlutoGridSelectingMode.row);
                                            },
                                            configuration: ProfessionalGridStyle.getConfiguration(),
                                            noRowsWidget: const Center(
                                              child: Text('No leads found'),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(LeadStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedStatus = selected ? status : null;
          });
        },
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
        checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
