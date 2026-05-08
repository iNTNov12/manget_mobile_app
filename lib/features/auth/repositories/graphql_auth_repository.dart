import '../../../core/graphql/graphql_client.dart';
import '../../../core/graphql/mutations/auth_mutations.dart';
import '../../../core/graphql/queries/auth_queries.dart';
import '../../../core/constants/storage_keys.dart';
import '../models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GraphQLAuthRepository {
  final GraphQLClient _client;
  final SharedPreferences _prefs;

  GraphQLAuthRepository(this._client, this._prefs);

  Future<String> login(String email, String password) async {
    try {
      final data = await _client.mutate(
        AuthMutations.generateCustomerToken,
        variables: {
          'email': email,
          'password': password,
        },
      );

      final token = data['generateCustomerToken']['token'] as String;

      if (token.isEmpty) {
        throw 'Empty token received from server';
      }

      // Save token to SharedPreferences
      await _prefs.setString(StorageKeys.authToken, token);
      await _prefs.setString(StorageKeys.userEmail, email);
      await _prefs.setBool(StorageKeys.isLoggedIn, true);

      return token;
    } catch (e) {
      throw 'Login failed: $e';
    }
  }

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final data = await _client.mutate(
        AuthMutations.createCustomer,
        variables: {
          'firstname': firstName,
          'lastname': lastName,
          'email': email,
          'password': password,
        },
      );

      final customerData = data['createCustomer']['customer'];
      final user = UserModel.fromJson(customerData);

      // Automatically login after registration
      final token = await login(email, password);

      return user;
    } catch (e) {
      throw 'Registration failed: $e';
    }
  }

  Future<bool> logout() async {
    try {
      final data = await _client.mutate(AuthMutations.revokeCustomerToken);

      // Clear stored credentials
      await _prefs.remove(StorageKeys.authToken);
      await _prefs.remove(StorageKeys.userEmail);
      await _prefs.setBool(StorageKeys.isLoggedIn, false);

      return data['revokeCustomerToken']['result'] as bool;
    } catch (e) {
      // Even if GraphQL fails, clear local storage
      await _prefs.remove(StorageKeys.authToken);
      await _prefs.remove(StorageKeys.userEmail);
      await _prefs.setBool(StorageKeys.isLoggedIn, false);
      throw 'Logout failed: $e';
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final data = await _client.query(AuthQueries.getCustomer);
      final customerData = data['customer'];

      if (customerData == null) {
        throw 'User not found';
      }

      return UserModel.fromJson(customerData);
    } catch (e) {
      throw 'Failed to get user: $e';
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      // First check local storage
      final hasToken = _prefs.getString(StorageKeys.authToken) != null;
      if (!hasToken) return false;

      // Verify token is still valid by querying customer
      final data = await _client.query(AuthQueries.isCustomerLoggedIn);
      return data['customer'] != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> requestPasswordReset(String email) async {
    try {
      await _client.mutate(
        AuthMutations.requestPasswordResetEmail,
        variables: {'email': email},
      );
    } catch (e) {
      throw 'Password reset request failed: $e';
    }
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      await _client.mutate(
        AuthMutations.resetPassword,
        variables: {
          'email': email,
          'resetPasswordToken': resetToken,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw 'Password reset failed: $e';
    }
  }

  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    try {
      final variables = <String, dynamic>{};
      if (firstName != null) variables['firstname'] = firstName;
      if (lastName != null) variables['lastname'] = lastName;
      if (email != null) variables['email'] = email;

      final data = await _client.mutate(
        AuthMutations.updateCustomer,
        variables: variables,
      );

      final customerData = data['updateCustomer']['customer'];
      return UserModel.fromJson(customerData);
    } catch (e) {
      throw 'Profile update failed: $e';
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _client.mutate(
        AuthMutations.changeCustomerPassword,
        variables: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw 'Password change failed: $e';
    }
  }
}
