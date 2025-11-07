import 'package:flutter/material.dart';
import '../models/user.dart';
import '../widgets/dashboard_layout.dart';
import 'admin/business_list_screen.dart';
import 'admin/dashboard_screen.dart';
import 'admin/branch_list_screen.dart';
import 'admin/manager_list_screen.dart';
import 'admin/counsellor_list_screen.dart';
import 'admin/university_list_screen.dart';
import 'admin/course_list_screen.dart';
import 'admin/student_list_screen.dart';
import '../screens/leads_list_screen.dart';
import 'manager/dashboard_screen.dart';
import 'manager/counsellor_list_screen.dart';
import 'manager/leads_list_screen.dart';
import 'manager/student_list_screen.dart';
import 'counsellor/dashboard_screen.dart';
import 'counsellor/leads_list_screen.dart';
import 'counsellor/student_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Widget _currentScreen = const AdminDashboardScreen();

  void _navigateTo(String route) {
    setState(() {
      switch (route) {
        case '/admin/dashboard':
          _currentScreen = const AdminDashboardScreen();
          break;
        case '/admin/business':
          _currentScreen = const BusinessListScreen();
          break;
        case '/admin/branches':
          _currentScreen = const BranchListScreen();
          break;
        case '/admin/managers':
          _currentScreen = const ManagerListScreen();
          break;
        case '/admin/counsellors':
          _currentScreen = const CounsellorListScreen();
          break;
        case '/admin/universities':
          _currentScreen = const UniversityListScreen();
          break;
        case '/admin/courses':
          _currentScreen = const CourseListScreen();
          break;
        case '/admin/students':
          _currentScreen = const StudentListScreen();
          break;
        case '/admin/leads':
          _currentScreen = const LeadsListScreen();
          break;
        default:
          _currentScreen = const AdminDashboardScreen();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      userRole: UserRole.admin,
      navigatorKey: _navigatorKey,
      onNavigate: _navigateTo,
      child: _currentScreen,
    );
  }
}

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Widget _currentScreen = const ManagerDashboardScreen();

  void _navigateTo(String route) {
    setState(() {
      switch (route) {
        case '/manager/dashboard':
          _currentScreen = const ManagerDashboardScreen();
          break;
        case '/manager/counsellors':
          _currentScreen = const ManagerCounsellorListScreen();
          break;
        case '/manager/leads':
          _currentScreen = const ManagerLeadsListScreen();
          break;
        case '/manager/universities':
          _currentScreen = const UniversityListScreen();
          break;
        case '/manager/students':
          _currentScreen = const ManagerStudentListScreen();
          break;
        default:
          _currentScreen = const ManagerDashboardScreen();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      userRole: UserRole.manager,
      navigatorKey: _navigatorKey,
      onNavigate: _navigateTo,
      child: _currentScreen,
    );
  }
}

class CounsellorDashboard extends StatefulWidget {
  const CounsellorDashboard({super.key});

  @override
  State<CounsellorDashboard> createState() => _CounsellorDashboardState();
}

class _CounsellorDashboardState extends State<CounsellorDashboard> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Widget _currentScreen = const CounsellorDashboardScreen();

  void _navigateTo(String route) {
    setState(() {
      switch (route) {
        case '/counsellor/dashboard':
          _currentScreen = const CounsellorDashboardScreen();
          break;
        case '/counsellor/leads':
          _currentScreen = const CounsellorLeadsListScreen();
          break;
        case '/counsellor/universities':
          _currentScreen = const UniversityListScreen();
          break;
        case '/counsellor/students':
          _currentScreen = const CounsellorStudentListScreen();
          break;
        default:
          _currentScreen = const CounsellorDashboardScreen();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      userRole: UserRole.counsellor,
      navigatorKey: _navigatorKey,
      onNavigate: _navigateTo,
      child: _currentScreen,
    );
  }
}

