import 'package:course_app/core/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../data/auth_repository.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

final userDataProvider = FutureProvider.family<UserModel?, String>((ref, uid) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.getUserData(uid);
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider)),
);

class AuthState {
  final bool isLoading;
  final String? error;
  final UserModel? user;

  AuthState({
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    UserModel? user,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      user: user ?? this.user,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(AuthState());

  Future<void> signIn(String email, String password, [UserRole? expectedRole]) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final credential = await _authRepository.signInWithEmailAndPassword(
        email,
        password,
      );
      
      if (credential?.user != null) {
        final userData = await _authRepository.getUserData(credential!.user!.uid);
        
        if (userData == null) {
          throw Exception('User data not found. Please contact support.');
        }
        
        // Validate role if provided
        if (expectedRole != null && userData.role != expectedRole) {
          await _authRepository.signOut(); // Sign out if role doesn't match
          throw Exception('Invalid role selected. Please select the correct role for your account.');
        }
        
        state = state.copyWith(isLoading: false, user: userData);
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email. Please sign up first.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid email or password. Please check your credentials.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled. Please contact support.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> signUp(
    String email,
    String password,
    String name,
    UserRole role,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final credential = await _authRepository.createUserWithEmailAndPassword(
        email,
        password,
        name,
        role,
      );
      
      if (credential?.user != null) {
        final userData = await _authRepository.getUserData(credential!.user!.uid);
        state = state.copyWith(isLoading: false, user: userData);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    state = AuthState();
  }
}


