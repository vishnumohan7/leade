import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/lead.dart';
import '../models/user.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class LeadFormScreen extends StatefulWidget {
  final Lead? lead;
  final String? branchId;
  final String? managerId;
  final String? businessId;

  const LeadFormScreen({
    super.key,
    this.lead,
    this.branchId,
    this.managerId,
    this.businessId,
  });

  @override
  State<LeadFormScreen> createState() => _LeadFormScreenState();
}

class _LeadFormScreenState extends State<LeadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _companyController;
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late TextEditingController _estimatedValueController;

  LeadStatus _selectedStatus = LeadStatus.newLead;
  String? _selectedCounsellorId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final lead = widget.lead;
    _nameController = TextEditingController(text: lead?.name ?? '');
    _emailController = TextEditingController(text: lead?.email ?? '');
    _phoneController = TextEditingController(text: lead?.phone ?? '');
    _companyController = TextEditingController(text: lead?.company ?? '');
    _titleController = TextEditingController(text: lead?.title ?? '');
    _notesController = TextEditingController(text: lead?.notes ?? '');
    _estimatedValueController = TextEditingController(
      text: lead?.estimatedValue?.toString() ?? '',
    );
    _selectedStatus = lead?.status ?? LeadStatus.newLead;
    _selectedCounsellorId = lead?.counsellorId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    _estimatedValueController.dispose();
    super.dispose();
  }

  Future<void> _saveLead() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final lead = Lead(
        id: widget.lead?.id,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        company: _companyController.text.trim(),
        title: _titleController.text.trim().isEmpty
            ? null
            : _titleController.text.trim(),
        status: _selectedStatus,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        estimatedValue: _estimatedValueController.text.trim().isEmpty
            ? null
            : double.tryParse(_estimatedValueController.text.trim()),
        businessId: widget.lead?.businessId ?? widget.businessId,
        branchId: widget.lead?.branchId ?? widget.branchId,
        managerId: widget.lead?.managerId ?? widget.managerId,
        counsellorId: widget.lead?.counsellorId ?? _selectedCounsellorId,
        createdAt: widget.lead?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (widget.lead == null) {
        await _firestoreService.createLead(lead);
      } else {
        await _firestoreService.updateLead(lead);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.lead == null
                  ? 'Lead created successfully'
                  : 'Lead updated successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lead == null ? 'Add Lead' : 'Edit Lead'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyController,
              decoration: const InputDecoration(
                labelText: 'Company *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a company name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.work),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<LeadStatus>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
              items: LeadStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
            ),
            // Show counsellor dropdown if accessed from manager
            if (widget.managerId != null && widget.branchId != null) ...[
              const SizedBox(height: 16),
              StreamBuilder<List<AppUser>>(
                stream: _authService.getAllUsers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  
                  if (snapshot.hasData) {
                    final counsellors = snapshot.data!
                        .where((user) =>
                            user.role == UserRole.counsellor &&
                            user.branchId == widget.branchId &&
                            user.managerId == widget.managerId)
                        .toList();
                    
                    if (counsellors.isNotEmpty) {
                      return DropdownButtonFormField<String>(
                        value: _selectedCounsellorId,
                        decoration: const InputDecoration(
                          labelText: 'Assign to Counsellor',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                          helperText: 'Optional: Select a counsellor to assign this lead',
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('No Assignment'),
                          ),
                          ...counsellors.map((counsellor) {
                            return DropdownMenuItem<String>(
                              value: counsellor.uid,
                              child: Text(
                                counsellor.displayName ?? counsellor.email,
                              ),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCounsellorId = value;
                          });
                        },
                      );
                    } else {
                      // Show message if no counsellors available
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              border: Border.all(color: Colors.orange.shade200),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No counsellors available in your branch. Please create counsellors first.',
                                    style: TextStyle(
                                      color: Colors.orange.shade900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                  }
                  
                  // Show dropdown even if no data yet or error
                  return DropdownButtonFormField<String>(
                    value: _selectedCounsellorId,
                    decoration: const InputDecoration(
                      labelText: 'Assign to Counsellor',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                      helperText: 'Loading counsellors...',
                    ),
                    items: const [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text('No Assignment'),
                      ),
                    ],
                    onChanged: null,
                  );
                },
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _estimatedValueController,
              decoration: const InputDecoration(
                labelText: 'Estimated Value (\$)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveLead,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.lead == null ? 'Create Lead' : 'Update Lead',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

