import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/supabase_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'models/user.dart';
import 'screens/login_screen.dart';
import 'screens/dashboards.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage service
  await StorageService.init();
  
  try {
    await SupabaseService.initialize();
  } catch (e) {
    debugPrint('Supabase initialization error: $e');
  }
  
  runApp(const LeadeApp());
}

class LeadeApp extends StatelessWidget {
  const LeadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leade - Leads Management CRM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Check current session if stream hasn't emitted yet
        final session = snapshot.data?.session ?? 
                       SupabaseService.client.auth.currentSession;
        final user = session?.user;
        
        // If user is logged in, show appropriate dashboard based on role
        if (user != null) {
          return FutureBuilder<AppUser?>(
            future: authService.getCurrentUserData(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              final appUser = userSnapshot.data;
              if (appUser == null) {
                // User exists in auth but not in public.users table
                // Show error or create profile
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        const Text(
                          'User profile not found',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text('Please contact administrator'),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () async {
                            await authService.signOut();
                          },
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              // Route to appropriate dashboard based on role
              switch (appUser.role) {
                case UserRole.admin:
                  return const AdminDashboard();
                case UserRole.manager:
                  return const ManagerDashboard();
                case UserRole.counsellor:
                  return const CounsellorDashboard();
              }
            },
          );
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
