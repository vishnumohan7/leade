import 'package:flutter/material.dart';
import '../../services/crm_services.dart';
import '../../services/firestore_service.dart';
import '../../models/lead.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BusinessService _businessService = BusinessService();
    final BranchService _branchService = BranchService();
    final FirestoreService _leadService = FirestoreService();
    final StudentService _studentService = StudentService();
    final CourseService _courseService = CourseService();
    final UniversityService _universityService = UniversityService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats cards row 1
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<List>(
                    stream: _businessService.getBusinesses(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _StatCard(
                        title: 'Businesses',
                        value: count.toString(),
                        icon: Icons.business,
                        color: Colors.blue,
                        gradient: [Colors.blue.shade400, Colors.blue.shade600],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StreamBuilder<List>(
                    stream: _branchService.getBranches(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _StatCard(
                        title: 'Branches',
                        value: count.toString(),
                        icon: Icons.account_tree,
                        color: Colors.purple,
                        gradient: [Colors.purple.shade400, Colors.purple.shade600],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StreamBuilder<List>(
                    stream: _leadService.getLeads(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _StatCard(
                        title: 'Leads',
                        value: count.toString(),
                        icon: Icons.people,
                        color: Colors.green,
                        gradient: [Colors.green.shade400, Colors.green.shade600],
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
                    stream: _studentService.getStudents(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _StatCard(
                        title: 'Students',
                        value: count.toString(),
                        icon: Icons.person_outline,
                        color: Colors.orange,
                        gradient: [Colors.orange.shade400, Colors.orange.shade600],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StreamBuilder<List>(
                    stream: _courseService.getCourses(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _StatCard(
                        title: 'Courses',
                        value: count.toString(),
                        icon: Icons.book,
                        color: Colors.teal,
                        gradient: [Colors.teal.shade400, Colors.teal.shade600],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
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
            // Charts section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Overview Statistics',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 300,
                            child: StreamBuilder<List>(
                              stream: _businessService.getBusinesses(),
                              builder: (context, businessSnapshot) {
                                return StreamBuilder<List>(
                                  stream: _leadService.getLeads(),
                                  builder: (context, leadSnapshot) {
                                    return StreamBuilder<List>(
                                      stream: _studentService.getStudents(),
                                      builder: (context, studentSnapshot) {
                                        final businessCount = businessSnapshot.data?.length ?? 0;
                                        final leadCount = leadSnapshot.data?.length ?? 0;
                                        final studentCount = studentSnapshot.data?.length ?? 0;

                                        final total = businessCount + leadCount + studentCount;
                                        if (total == 0) {
                                          return const Center(
                                            child: Text('No data available'),
                                          );
                                        }

                                        return _SimplePieChart(
                                          businesses: businessCount,
                                          leads: leadCount,
                                          students: studentCount,
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recent Activity',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          StreamBuilder<List<Lead>>(
                            stream: _leadService.getLeads(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                                final recentLeads = snapshot.data!.take(5).toList();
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
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Quick actions
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _QuickActionButton(
                          icon: Icons.business,
                          label: 'Create Business',
                          color: Colors.blue,
                          onTap: () {
                            // Navigate to create business
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.people,
                          label: 'Add Lead',
                          color: Colors.green,
                          onTap: () {
                            // Navigate to create lead
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.person_outline,
                          label: 'Add Student',
                          color: Colors.orange,
                          onTap: () {
                            // Navigate to create student
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.book,
                          label: 'Add Course',
                          color: Colors.teal,
                          onTap: () {
                            // Navigate to create course
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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

class _SimplePieChart extends StatelessWidget {
  final int businesses;
  final int leads;
  final int students;

  const _SimplePieChart({
    required this.businesses,
    required this.leads,
    required this.students,
  });

  @override
  Widget build(BuildContext context) {
    final total = businesses + leads + students;
    if (total == 0) {
      return const Center(child: Text('No data'));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _LegendItem(
              color: Colors.blue,
              label: 'Businesses',
              value: businesses,
            ),
            _LegendItem(
              color: Colors.green,
              label: 'Leads',
              value: leads,
            ),
            _LegendItem(
              color: Colors.orange,
              label: 'Students',
              value: students,
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          width: 200,
          child: CustomPaint(
            painter: _PieChartPainter(
              businesses: businesses,
              leads: leads,
              students: students,
              total: total,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final int businesses;
  final int leads;
  final int students;
  final int total;

  _PieChartPainter({
    required this.businesses,
    required this.leads,
    required this.students,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    double startAngle = -90 * (3.14159 / 180);

    // Businesses
    if (businesses > 0) {
      final sweepAngle = (businesses / total) * 360 * (3.14159 / 180);
      final paint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      startAngle += sweepAngle;
    }

    // Leads
    if (leads > 0) {
      final sweepAngle = (leads / total) * 360 * (3.14159 / 180);
      final paint = Paint()
        ..color = Colors.green
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      startAngle += sweepAngle;
    }

    // Students
    if (students > 0) {
      final sweepAngle = (students / total) * 360 * (3.14159 / 180);
      final paint = Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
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

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
