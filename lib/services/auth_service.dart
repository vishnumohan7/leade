import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart';
import 'storage_service.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseService.client;
  static const String _creatingUserFlag = 'creating_user_flag';
  static const String _adminEmailKey = 'admin_email_before_creation';

  // Get current user stream
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Sign in with email and password
  Future<AppUser?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Clear any creation flags
        await StorageService.remove(_creatingUserFlag);
        await StorageService.remove(_adminEmailKey);
        
        // Get user data from public.users table
        try {
          return await _getUserData(response.user!.id);
        } catch (e) {
          // If user doesn't exist in public.users table, create it
          debugPrint('User not found in public.users, creating profile...');
          final user = response.user!;
          final appUser = AppUser(
            uid: user.id,
            email: user.email ?? email,
            displayName: user.userMetadata?['display_name'] as String?,
            role: UserRoleExtension.fromString(
              user.userMetadata?['role'] as String? ?? 'counsellor',
            ),
          );
          await _createUserProfile(appUser);
          return appUser;
        }
      }
      return null;
    } catch (e) {
      // Re-throw with more context
      final errorMsg = e.toString();
      if (errorMsg.contains('Invalid login credentials') || 
          errorMsg.contains('invalid_credentials')) {
        throw Exception('Invalid email or password');
      } else if (errorMsg.contains('Email not confirmed')) {
        throw Exception('Please verify your email before signing in');
      }
      throw Exception('Sign in failed: $errorMsg');
    }
  }

  // Sign up with email and password (for admin creating users)
  // This method is used by admin to create managers/counsellors
  // Uses Edge Function to avoid session issues
  Future<AppUser?> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
    UserRole role, {
    String? businessId,
    String? branchId,
    String? managerId,
  }) async {
    // IMPORTANT: Always try Edge Function first - it preserves admin session
    // Only fall back if Edge Function is completely unavailable (not just on error)
    debugPrint('=== Creating user via Edge Function ===');
    debugPrint('Email: $email, Role: ${role.value}');
    
    try {
      final result = await createUserViaEdgeFunction(
        email,
        password,
        displayName,
        role,
        businessId: businessId,
        branchId: branchId,
        managerId: managerId,
      );
      debugPrint('=== ✅ Edge Function SUCCESS - Admin session preserved ===');
      return result;
    } catch (e) {
      debugPrint('=== ❌ Edge Function FAILED: $e ===');
      debugPrint('=== This will cause admin logout - Edge Function must be fixed ===');
      
      // Don't fall back automatically - throw error instead
      // This forces us to fix the Edge Function rather than silently logging out admin
      throw Exception(
        'Failed to create user via Edge Function. '
        'Please check Edge Function deployment and configuration. '
        'Error: $e'
      );
      
      // Only uncomment below if you absolutely need fallback (not recommended)
      // debugPrint('=== Falling back to direct method (WILL CAUSE LOGOUT) ===');
      // return await createUserAccount(
      //   email,
      //   password,
      //   displayName,
      //   role,
      //   businessId: businessId,
      //   branchId: branchId,
      //   managerId: managerId,
      // );
    }
  }

  // Create user via Edge Function (recommended - preserves admin session)
  Future<AppUser?> createUserViaEdgeFunction(
    String email,
    String password,
    String displayName,
    UserRole role, {
    String? businessId,
    String? branchId,
    String? managerId,
  }) async {
    try {
      // Validate email format
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address');
      }

      // Get current session for authorization
      final session = _supabase.auth.currentSession;
      if (session == null) {
        throw Exception('Admin session not found. Please sign in again.');
      }

      debugPrint('📞 Calling Edge Function: create-user');
      debugPrint('   Admin email: ${session.user.email}');
      debugPrint('   Admin session token exists: ${session.accessToken.isNotEmpty}');
      debugPrint('   Access token length: ${session.accessToken.length}');

      // Use HTTP client directly to ensure Authorization header is sent correctly
      const supabaseUrl = 'https://gyqgietzqratsqthzxpl.supabase.co';
      const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd5cWdpZXR6cXJhdHNxdGh6eHBsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI0MTY0MzEsImV4cCI6MjA3Nzk5MjQzMX0.O17iz_MoswUEBfVcndF3SPwJzxWPutS9PeGFjQARqa8';
      final functionUrl = '$supabaseUrl/functions/v1/create-user';
      
      final authHeader = 'Bearer ${session.accessToken}';
      debugPrint('   Function URL: $functionUrl');
      debugPrint('   Auth header (first 50 chars): ${authHeader.substring(0, authHeader.length > 50 ? 50 : authHeader.length)}...');
      
      final response = await http.post(
        Uri.parse(functionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authHeader,
          'apikey': supabaseKey,
        },
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': password,
          'displayName': displayName,
          'role': role.value,
          'businessId': businessId,
          'branchId': branchId,
          'managerId': managerId,
        }),
      );

      debugPrint('📥 Edge Function response received');
      debugPrint('   Status: ${response.statusCode}');
      debugPrint('   Headers: ${response.headers}');
      debugPrint('   Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['success'] == true && data['user'] != null) {
          final userData = data['user'] as Map<String, dynamic>;
          
          // Verify admin session is still active
          final currentSession = _supabase.auth.currentSession;
          if (currentSession == null) {
            debugPrint('⚠️ WARNING: Admin session lost after Edge Function call!');
            throw Exception('Admin session was lost. This should not happen with Edge Function.');
          }
          
          debugPrint('✅ User created successfully');
          debugPrint('✅ Admin session preserved: ${currentSession.user.email}');
          
          return AppUser(
            uid: userData['uid'] as String,
            email: userData['email'] as String,
            displayName: userData['displayName'] as String,
            role: role,
            businessId: userData['businessId'] as String?,
            branchId: userData['branchId'] as String?,
            managerId: userData['managerId'] as String?,
          );
        } else {
          final errorMsg = data['error'] as String? ?? 'Failed to create user';
          debugPrint('❌ Edge Function returned error: $errorMsg');
          throw Exception(errorMsg);
        }
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>?;
        final errorMsg = errorData?['error'] as String? ?? 
                        'Failed to create user: ${response.statusCode}';
        debugPrint('❌ Edge Function failed with status ${response.statusCode}');
        debugPrint('   Error message: $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      debugPrint('💥 Exception in createUserViaEdgeFunction: $e');
      final errorMsg = e.toString();
      if (errorMsg.contains('email_address_invalid') || 
          errorMsg.contains('Invalid email')) {
        throw Exception('Invalid email address. Please check the email format.');
      } else if (errorMsg.contains('User already registered') ||
                 errorMsg.contains('already exists')) {
        throw Exception('A user with this email already exists.');
      } else if (errorMsg.contains('Password')) {
        throw Exception('Password is too weak. Please use a stronger password.');
      }
      // Re-throw to show actual error
      rethrow;
    }
  }

  // Create user account (for admin creating users)
  // IMPORTANT: This preserves the admin session by restoring it after user creation
  Future<AppUser?> createUserAccount(
    String email,
    String password,
    String displayName,
    UserRole role, {
    String? businessId,
    String? branchId,
    String? managerId,
  }) async {
    try {
      // Validate email format
      if (!email.contains('@') || !email.contains('.')) {
        throw Exception('Please enter a valid email address');
      }
      
      // Store current admin session BEFORE creating user
      final adminSession = _supabase.auth.currentSession;
      final adminRefreshToken = adminSession?.refreshToken;
      final adminAccessToken = adminSession?.accessToken;
      
      if (adminSession == null || adminRefreshToken == null) {
        throw Exception('Admin session not found. Please sign in again.');
      }
      
      debugPrint('Stored admin session tokens before user creation');
      
      // Create the user (this will sign them in temporarily)
      final response = await _supabase.auth.signUp(
        email: email.trim().toLowerCase(), // Normalize email
        password: password,
        data: {
          'display_name': displayName,
          'role': role.value,
        },
      );

      if (response.user != null) {
        // Create user document in public.users table
        final appUser = AppUser(
          uid: response.user!.id,
          email: email.trim().toLowerCase(),
          displayName: displayName,
          role: role,
          businessId: businessId,
          branchId: branchId,
          managerId: managerId,
        );

        await _createUserProfile(appUser);
        debugPrint('User profile created successfully');
        
        // CRITICAL: Sign out the newly created user
        // This invalidates ALL tokens, including the admin's refresh token
        await _supabase.auth.signOut();
        debugPrint('Signed out newly created user');
        
        // After signOut, we need to restore admin session
        // The refresh token is now invalid, so we can't use refreshSession
        // However, we can try to use setSession with the access token
        // But access tokens expire quickly, so this might not work
        
        // Try to restore using the stored access token
        // Note: This might fail if the token has expired
        if (adminAccessToken != null) {
          try {
            debugPrint('Attempting to restore admin session with stored access token...');
            await _supabase.auth.setSession(adminAccessToken);
            debugPrint('Admin session restored successfully!');
          } catch (e) {
            debugPrint('Failed to restore admin session: $e');
            debugPrint('This is expected if the access token expired.');
            debugPrint('Admin will need to sign in again.');
            
            // Store admin email for pre-filling login form
            if (adminSession.user.email != null) {
              await StorageService.setString('last_admin_email', adminSession.user.email!);
            }
          }
        } else {
          debugPrint('No admin access token available for restoration');
          // Store admin email for pre-filling login form
          if (adminSession.user.email != null) {
            await StorageService.setString('last_admin_email', adminSession.user.email!);
          }
        }
        
        return appUser;
      }
      return null;
    } catch (e) {
      // Improve error messages
      final errorMsg = e.toString();
      if (errorMsg.contains('email_address_invalid') || 
          errorMsg.contains('Invalid email')) {
        throw Exception('Invalid email address. Please check the email format.');
      } else if (errorMsg.contains('User already registered')) {
        throw Exception('A user with this email already exists.');
      } else if (errorMsg.contains('Password')) {
        throw Exception('Password is too weak. Please use a stronger password.');
      } else if (errorMsg.contains('admin session was lost')) {
        // Re-throw session restoration errors as-is
        throw e;
      }
      throw Exception('Create user failed: $errorMsg');
    }
  }

  // Create user profile in public.users table
  Future<void> _createUserProfile(AppUser appUser) async {
    await _supabase.from('users').insert({
      'id': appUser.uid,
      'email': appUser.email,
      'display_name': appUser.displayName,
      'role': appUser.role.value,
      'business_id': appUser.businessId,
      'branch_id': appUser.branchId,
      'manager_id': appUser.managerId,
      'created_at': appUser.createdAt.toIso8601String(),
    });
  }

  // Get user data from public.users table
  Future<AppUser?> _getUserData(String uid) async {
    try {
      debugPrint('Fetching user data for UID: $uid');
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', uid)
          .single();

      debugPrint('User data found: ${response.toString()}');
      return AppUser.fromSupabase(response);
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      throw Exception('Failed to get user data: $e');
    }
  }

  // Get current user's AppUser data
  Future<AppUser?> getCurrentUserData() async {
    final user = currentUser;
    debugPrint('Getting current user data. User: ${user?.id}');
    if (user != null) {
      try {
        return await _getUserData(user.id);
      } catch (e) {
        debugPrint('Error getting user data: $e');
        // Try to auto-create if user doesn't exist
        try {
          debugPrint('Attempting to auto-create user profile...');
          final appUser = AppUser(
            uid: user.id,
            email: user.email ?? '',
            displayName: user.userMetadata?['display_name'] as String?,
            role: UserRoleExtension.fromString(
              user.userMetadata?['role'] as String? ?? 'counsellor',
            ),
          );
          await _createUserProfile(appUser);
          debugPrint('User profile created successfully');
          return appUser;
        } catch (createError) {
          debugPrint('Failed to auto-create user profile: $createError');
          return null;
        }
      }
    }
    return null;
  }

  // Sign out
  Future<void> signOut() async {
    await StorageService.remove(_creatingUserFlag);
    await StorageService.remove(_adminEmailKey);
    await StorageService.remove('last_admin_email');
    await _supabase.auth.signOut();
  }

  // Update user role (Admin only)
  Future<void> updateUserRole(String uid, UserRole newRole) async {
    try {
      await _supabase.from('users').update({
        'role': newRole.value,
      }).eq('id', uid);
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }

  // Get all users (Admin only)
  Stream<List<AppUser>> getAllUsers() {
    return _supabase
        .from('users')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => AppUser.fromSupabase(json)).toList());
  }

  // Get managers by branch
  Stream<List<AppUser>> getManagersByBranch(String branchId) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['id'])
        .map((data) {
          return data
              .where((json) => 
                  json['role'] == UserRole.manager.value &&
                  json['branch_id'] == branchId)
              .map((json) => AppUser.fromSupabase(json))
              .toList();
        });
  }

  // Check if we're in the process of creating a user
  Future<bool> isCreatingUser() async {
    final value = await StorageService.getBool(_creatingUserFlag);
    return value ?? false;
  }

  // Get stored admin email (for pre-filling login form after user creation)
  Future<String?> getStoredAdminEmail() async {
    // Check both keys for backward compatibility
    final email1 = await StorageService.getString('last_admin_email');
    if (email1 != null) return email1;
    return await StorageService.getString(_adminEmailKey);
  }

  // Clear the creating user flag
  Future<void> clearCreatingUserFlag() async {
    await StorageService.remove(_creatingUserFlag);
    await StorageService.remove(_adminEmailKey);
  }
}

