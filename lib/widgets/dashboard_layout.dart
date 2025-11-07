import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class DashboardLayout extends StatefulWidget {
  final UserRole userRole;
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;
  final Function(String)? onNavigate;

  const DashboardLayout({
    super.key,
    required this.userRole,
    required this.child,
    required this.navigatorKey,
    this.onNavigate,
  });

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  List<NavigationItem> get _navigationItems {
    switch (widget.userRole) {
      case UserRole.admin:
        return [
          NavigationItem(
            icon: Icons.dashboard,
            label: 'Dashboard',
            route: '/admin/dashboard',
          ),
          NavigationItem(
            icon: Icons.business,
            label: 'Business',
            route: '/admin/business',
          ),
          NavigationItem(
            icon: Icons.account_tree,
            label: 'Branches',
            route: '/admin/branches',
          ),
          NavigationItem(
            icon: Icons.people,
            label: 'Managers',
            route: '/admin/managers',
          ),
          NavigationItem(
            icon: Icons.person,
            label: 'Counsellors',
            route: '/admin/counsellors',
          ),
          NavigationItem(
            icon: Icons.school,
            label: 'Universities',
            route: '/admin/universities',
          ),
          NavigationItem(
            icon: Icons.book,
            label: 'Courses',
            route: '/admin/courses',
          ),
          NavigationItem(
            icon: Icons.person_outline,
            label: 'Students',
            route: '/admin/students',
          ),
          NavigationItem(
            icon: Icons.people,
            label: 'Leads',
            route: '/admin/leads',
          ),
        ];
      case UserRole.manager:
        return [
          NavigationItem(
            icon: Icons.dashboard,
            label: 'Dashboard',
            route: '/manager/dashboard',
          ),
          NavigationItem(
            icon: Icons.person,
            label: 'Counsellors',
            route: '/manager/counsellors',
          ),
          NavigationItem(
            icon: Icons.people,
            label: 'Leads',
            route: '/manager/leads',
          ),
          NavigationItem(
            icon: Icons.school,
            label: 'Universities',
            route: '/manager/universities',
          ),
          NavigationItem(
            icon: Icons.person_outline,
            label: 'Students',
            route: '/manager/students',
          ),
        ];
      case UserRole.counsellor:
        return [
          NavigationItem(
            icon: Icons.dashboard,
            label: 'Dashboard',
            route: '/counsellor/dashboard',
          ),
          NavigationItem(
            icon: Icons.people,
            label: 'Leads',
            route: '/counsellor/leads',
          ),
          NavigationItem(
            icon: Icons.school,
            label: 'Universities',
            route: '/counsellor/universities',
          ),
          NavigationItem(
            icon: Icons.person_outline,
            label: 'Students',
            route: '/counsellor/students',
          ),
        ];
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authService.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: Colors.blue.shade700,
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Leade CRM',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder(
                        future: _authService.getCurrentUserData(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data != null) {
                            final user = snapshot.data!;
                            return Text(
                              user.role.displayName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),
                Divider(color: Colors.white.withOpacity(0.2)),
                // Navigation items
                Expanded(
                  child: ListView.builder(
                    itemCount: _navigationItems.length,
                    itemBuilder: (context, index) {
                      final item = _navigationItems[index];
                      final isSelected = _selectedIndex == index;
                      return ListTile(
                        leading: Icon(
                          item.icon,
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withOpacity(0.7),
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withOpacity(0.7),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade800,
                        onTap: () {
                          setState(() {
                            _selectedIndex = index;
                          });
                          if (widget.onNavigate != null) {
                            widget.onNavigate!(item.route);
                          } else {
                            widget.navigatorKey.currentState?.pushNamed(item.route);
                          }
                        },
                      );
                    },
                  ),
                ),
                Divider(color: Colors.white.withOpacity(0.2)),
                // User menu
                ListTile(
                  leading: FutureBuilder(
                    future: _authService.getCurrentUserData(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final user = snapshot.data!;
                        return CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            user.email[0].toUpperCase(),
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                        );
                      }
                      return const CircleAvatar();
                    },
                  ),
                  title: FutureBuilder(
                    future: _authService.getCurrentUserData(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final user = snapshot.data!;
                        return Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  trailing: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),
                  onTap: _handleLogout,
                ),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final String label;
  final String route;

  NavigationItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

