import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../models/user.dart';
import '../../models/business.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/crm_services.dart';

class CounsellorFormScreen extends StatefulWidget {
  final String? businessId;
  final String? branchId;
  final String? managerId;

  const CounsellorFormScreen({
    super.key,
    this.businessId,
    this.branchId,
    this.managerId,
  });

  @override
  State<CounsellorFormScreen> createState() => _CounsellorFormScreenState();
}

class _CounsellorFormScreenState extends State<CounsellorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();
  final BusinessService _businessService = BusinessService();
  final BranchService _branchService = BranchService();
  String? _selectedBusinessId;
  String? _selectedBranchId;
  String? _selectedManagerId;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _selectedBusinessId = widget.businessId;
    _selectedBranchId = widget.branchId;
    _selectedManagerId = widget.managerId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createCounsellor() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }
    if (_selectedBusinessId == null || _selectedBranchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select business and branch')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.signUpWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
        UserRole.counsellor,
        businessId: _selectedBusinessId,
        branchId: _selectedBranchId,
        managerId: _selectedManagerId,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Counsellor created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to create counsellor';
        
        // Extract meaningful error message
        final errorString = e.toString();
        if (errorString.contains('Edge Function')) {
          errorMessage = 'Edge Function error: Please check if the create-user function is deployed and configured correctly.';
        } else if (errorString.contains('already exists') || errorString.contains('already registered')) {
          errorMessage = 'A user with this email already exists.';
        } else if (errorString.contains('Invalid email')) {
          errorMessage = 'Invalid email address. Please check the email format.';
        } else if (errorString.contains('Password')) {
          errorMessage = 'Password is too weak. Please use a stronger password (at least 6 characters).';
        } else if (errorString.contains('session')) {
          errorMessage = 'Session error: Please sign in again and try creating the counsellor.';
        } else {
          // Show the actual error message
          errorMessage = errorString.replaceAll('Exception: ', '').replaceAll('Error: ', '');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
        
        // Also print to console for debugging
        debugPrint('Counsellor creation error: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Counsellor'),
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
                        _selectedBranchId = null;
                        _selectedManagerId = null;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Please select a business' : null,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            if (_selectedBusinessId != null) ...[
              const SizedBox(height: 16),
              StreamBuilder<List<Branch>>(
                stream: _branchService.getBranches(
                  businessId: _selectedBusinessId,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return DropdownButtonFormField<String>(
                      value: _selectedBranchId,
                      decoration: const InputDecoration(
                        labelText: 'Branch *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.account_tree),
                      ),
                      items: snapshot.data!.map((branch) {
                        return DropdownMenuItem(
                          value: branch.id,
                          child: Text(branch.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedBranchId = value;
                          _selectedManagerId = null;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Please select a branch' : null,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
            if (_selectedBranchId != null) ...[
              const SizedBox(height: 16),
              StreamBuilder<List<AppUser>>(
                stream: _authService.getManagersByBranch(_selectedBranchId!),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return DropdownButtonFormField<String>(
                      value: _selectedManagerId,
                      decoration: const InputDecoration(
                        labelText: 'Manager',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('No Manager (Optional)'),
                        ),
                        ...snapshot.data!.map((manager) {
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
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
                hintText: 'example@domain.com',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an email';
                }
                final email = value.trim().toLowerCase();
                // Better email validation
                final emailRegex = RegExp(
                  r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                );
                if (!emailRegex.hasMatch(email)) {
                  return 'Please enter a valid email address';
                }
                // Supabase might reject test domains, warn user
                if (email.contains('@test.') || email.contains('@example.')) {
                  return 'Please use a real email domain (not test/example)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password *',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              obscureText: _obscurePassword,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Please enter password';
                if (value!.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'Confirm Password *',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
              obscureText: _obscureConfirmPassword,
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please confirm password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _createCounsellor,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Create Counsellor'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

