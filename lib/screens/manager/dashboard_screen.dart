import 'package:flutter/material.dart';
import '../../services/crm_services.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import '../../models/lead.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService _authService = AuthService();
    final FirestoreService _leadService = FirestoreService();
    final StudentService _studentService = StudentService();
    final UniversityService _universityService = UniversityService();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: FutureBuilder<AppUser?>(
        future: _authService.getCurrentUserData(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData || userSnapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final manager = userSnapshot.data!;
          final branchId = manager.branchId;

          if (branchId == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Branch not assigned',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Please contact administrator to assign a branch'),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome section
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey[200]!),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.dashboard,
                            size: 40,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome, ${manager.displayName ?? manager.email}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Manager Dashboard',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Stats cards row 1
                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<List<AppUser>>(
                        stream: _authService.getAllUsers(),
                        builder: (context, snapshot) {
                          final counsellors = (snapshot.data ?? [])
                              .where((u) => u.role == UserRole.counsellor && u.branchId == branchId)
                              .length;
                          return _StatCard(
                            title: 'Counsellors',
                            value: counsellors.toString(),
                            icon: Icons.person,
                            color: Colors.purple,
                            gradient: [Colors.purple.shade400, Colors.purple.shade600],
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StreamBuilder<List<Lead>>(
                        stream: _leadService.getLeads(),
                        builder: (context, snapshot) {
                          final leads = (snapshot.data ?? [])
                              .where((lead) => lead.branchId == branchId)
                              .length;
                          return _StatCard(
                            title: 'Leads',
                            value: leads.toString(),
                            icon: Icons.people,
                            color: Colors.green,
                            gradient: [Colors.green.shade400, Colors.green.shade600],
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StreamBuilder<List>(
                        stream: _studentService.getStudents(),
                        builder: (context, snapshot) {
                          final students = (snapshot.data ?? [])
                              .where((student) => student.branchId == branchId)
                              .length;
                          return _StatCard(
                            title: 'Students',
                            value: students.toString(),
                            icon: Icons.person_outline,
                            color: Colors.orange,
                            gradient: [Colors.orange.shade400, Colors.orange.shade600],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Stats cards row 2
                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<List>(
                        stream: _universityService.getUniversities(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.length ?? 0;
                          return _StatCard(
                            title: 'Universities',
                            value: count.toString(),
                            icon: Icons.school,
                            color: Colors.indigo,
                            gradient: [Colors.indigo.shade400, Colors.indigo.shade600],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Recent Leads
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey[200]!),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recent Leads',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<List<Lead>>(
                          stream: _leadService.getLeads(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                              final recentLeads = snapshot.data!
                                  .where((lead) => lead.branchId == branchId)
                                  .take(5)
                                  .toList();
                              if (recentLeads.isEmpty) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(32.0),
                                    child: Text('No leads found for your branch'),
                                  ),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: recentLeads.length,
                                itemBuilder: (context, index) {
                                  final lead = recentLeads[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.green.shade100,
                                      child: Icon(Icons.person, color: Colors.green.shade700),
                                    ),
                                    title: Text(lead.name),
                                    subtitle: Text(lead.email),
                                    trailing: Text(
                                      _formatDate(lead.createdAt),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text('No recent activity'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final List<Color> gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

