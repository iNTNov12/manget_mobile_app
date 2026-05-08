import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/storage_keys.dart';
import '../models/user_model.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

class AuthRepository {
  final DioClient _dioClient;
  final SharedPreferences _prefs;

  AuthRepository(this._dioClient, this._prefs);

  Future<String> login(String email, String password) async {
    try {
      final response = await _dioClient.postWithoutAuth(
        ApiConstants.login,
        data: LoginRequest(username: email, password: password).toJson(),
      );

      String token;
      if (response.data is String) {
        token = (response.data as String).trim().replaceAll('"', '');
      } else {
        throw 'Invalid token format received from server';
      }

      if (token.isEmpty) {
        throw 'Empty token received from server';
      }

      await _prefs.setString(StorageKeys.authToken, token);
      await _prefs.setString(StorageKeys.userEmail, email);
      await _prefs.setBool(StorageKeys.isLoggedIn, true);

      return token;
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel> register(RegisterRequest request) async {
    try {
      final response = await _dioClient.postWithoutAuth(
        ApiConstants.register,
        data: request.toJson(),
      );

      final user = UserModel.fromJson(response.data);

      final token = await login(request.email, request.password);
      await _prefs.setString(StorageKeys.authToken, token);

      return user;
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dioClient.get(ApiConstants.customerInfo);
      final user = UserModel.fromJson(response.data);
      if (user.id != null) {
        await _prefs.setInt(StorageKeys.userId, user.id!);
      }
      return user;
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> logout() async {
    await _prefs.remove(StorageKeys.authToken);
    await _prefs.remove(StorageKeys.userEmail);
    await _prefs.remove(StorageKeys.userId);
    await _prefs.setBool(StorageKeys.isLoggedIn, false);
  }

  Future<bool> isLoggedIn() async {
    return _prefs.getBool(StorageKeys.isLoggedIn) ?? false;
  }

  Future<String?> getToken() async {
    return _prefs.getString(StorageKeys.authToken);
  }

  Future<String?> getUserEmail() async {
    return _prefs.getString(StorageKeys.userEmail);
  }

  Future<void> enableBiometric(bool enable) async {
    await _prefs.setBool(StorageKeys.biometricEnabled, enable);
  }

  Future<bool> isBiometricEnabled() async {
    return _prefs.getBool(StorageKeys.biometricEnabled) ?? false;
  }
}
