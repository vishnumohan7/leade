import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/crm_services.dart';

class BusinessFormScreen extends StatefulWidget {
  final Business? business;

  const BusinessFormScreen({super.key, this.business});

  @override
  State<BusinessFormScreen> createState() => _BusinessFormScreenState();
}

class _BusinessFormScreenState extends State<BusinessFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _officeNumberController = TextEditingController();
  final _gstNoController = TextEditingController();
  final _registrationNoController = TextEditingController();
  final _emailController = TextEditingController();
  final BusinessService _businessService = BusinessService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.business != null) {
      _nameController.text = widget.business!.name;
      _addressController.text = widget.business!.address;
      _officeNumberController.text = widget.business!.officeNumber;
      _gstNoController.text = widget.business!.gstNo ?? '';
      _registrationNoController.text = widget.business!.registrationNo ?? '';
      _emailController.text = widget.business!.email;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _officeNumberController.dispose();
    _gstNoController.dispose();
    _registrationNoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveBusiness() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final business = Business(
        id: widget.business?.id,
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        officeNumber: _officeNumberController.text.trim(),
        gstNo: _gstNoController.text.trim().isEmpty
            ? null
            : _gstNoController.text.trim(),
        registrationNo: _registrationNoController.text.trim().isEmpty
            ? null
            : _registrationNoController.text.trim(),
        email: _emailController.text.trim(),
        createdAt: widget.business?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (widget.business == null) {
        await _businessService.createBusiness(business);
      } else {
        await _businessService.updateBusiness(business);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.business == null
                ? 'Business created successfully'
                : 'Business updated successfully'),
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
        title: Text(widget.business == null
            ? 'Create Business'
            : 'Edit Business'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Business Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter business name' : null,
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
              controller: _officeNumberController,
              decoration: const InputDecoration(
                labelText: 'Office Number *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter office number' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _gstNoController,
              decoration: const InputDecoration(
                labelText: 'GST No.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.receipt),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _registrationNoController,
              decoration: const InputDecoration(
                labelText: 'Registration No.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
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
                if (value?.isEmpty ?? true) return 'Please enter email';
                if (!value!.contains('@')) return 'Please enter valid email';
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveBusiness,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.business == null
                        ? 'Create Business'
                        : 'Update Business'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

