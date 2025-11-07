import 'package:flutter/material.dart';
import '../../models/branch.dart';
import '../../models/business.dart';
import '../../services/crm_services.dart';

class BranchFormScreen extends StatefulWidget {
  final Branch? branch;
  final String? businessId;

  const BranchFormScreen({super.key, this.branch, this.businessId});

  @override
  State<BranchFormScreen> createState() => _BranchFormScreenState();
}

class _BranchFormScreenState extends State<BranchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final BranchService _branchService = BranchService();
  final BusinessService _businessService = BusinessService();
  String? _selectedBusinessId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedBusinessId = widget.businessId;
    if (widget.branch != null) {
      _nameController.text = widget.branch!.name;
      _addressController.text = widget.branch!.address;
      _phoneNumberController.text = widget.branch!.phoneNumber ?? '';
      _emailController.text = widget.branch!.email ?? '';
      _selectedBusinessId = widget.branch!.businessId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveBranch() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBusinessId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a business')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final branch = Branch(
        id: widget.branch?.id,
        businessId: _selectedBusinessId!,
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim().isEmpty
            ? null
            : _phoneNumberController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        createdAt: widget.branch?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (widget.branch == null) {
        await _branchService.createBranch(branch);
      } else {
        await _branchService.updateBranch(branch);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.branch == null
                ? 'Branch created successfully'
                : 'Branch updated successfully'),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.branch == null ? 'Create Branch' : 'Edit Branch'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StreamBuilder<List<Business>>(
              stream: _businessService.getBusinesses(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  return DropdownButtonFormField<String>(
                    value: _selectedBusinessId,
                    decoration: const InputDecoration(
                      labelText: 'Business *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business),
                    ),
                    items: snapshot.data!.map((business) {
                      return DropdownMenuItem(
                        value: business.id,
                        child: Text(business.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBusinessId = value;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Please select a business' : null,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Branch Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.account_tree),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter branch name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 3,
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter address' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneNumberController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveBranch,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.branch == null
                        ? 'Create Branch'
                        : 'Update Branch'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

