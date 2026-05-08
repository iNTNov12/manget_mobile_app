import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/graphql/graphql_client.dart';
import '../models/auth_state.dart';
import '../models/register_request.dart';
import '../repositories/graphql_auth_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final graphQLClientProvider = Provider<GraphQLClient>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return GraphQLClient(prefs);
});

final authRepositoryProvider = Provider<GraphQLAuthRepository>((ref) {
  final client = ref.watch(graphQLClientProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return GraphQLAuthRepository(client, prefs);
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final GraphQLAuthRepository _repository;

  AuthNotifier(this._repository) : super(AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await _repository.isLoggedIn();
    if (isLoggedIn) {
      try {
        final user = await _repository.getCurrentUser();
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
        );
      } catch (e) {
        await _repository.logout();
        state = state.copyWith(isAuthenticated: false);
      }
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.login(email, password);
      final user = await _repository.getCurrentUser();
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: user,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> register(RegisterRequest request) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.register(
        firstName: request.firstName,
        lastName: request.lastName,
        email: request.email,
        password: request.password,
      );
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: user,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = AuthState();
  }
}
