import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/api_models.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  emailVerificationRequired,
}

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  ApiUser? _user;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  AuthStatus get status => _status;
  ApiUser? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;
  bool get needsEmailVerification =>
      _status == AuthStatus.emailVerificationRequired;

  // Initialize auth state
  Future<void> initAuth() async {
    print('🔍 DEBUG: Initializing auth state...');
    _setLoading(true);

    try {
      // Check if user has stored token
      final token = await ApiService.getToken();
      print('🔍 DEBUG: Stored token found: ${token != null}');

      if (token != null) {
        print('🔍 DEBUG: Validating token with server...');
        // Try to get user data from API
        final response = await ApiService.getMe();
        if (response.success && response.data != null) {
          _user = response.data;
          _status = AuthStatus.authenticated;
          print('🔍 DEBUG: User authenticated successfully: ${_user?.name}');
        } else {
          // Token might be expired, clear it
          print('🔍 DEBUG: Token validation failed, clearing tokens');
          await ApiService.clearTokens();
          _status = AuthStatus.unauthenticated;
        }
      } else {
        print('🔍 DEBUG: No stored token found');
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      print('🔍 DEBUG: Auth init error: $e');
      _status = AuthStatus.unauthenticated;
      await ApiService.clearTokens();
    } finally {
      _setLoading(false);
      print('🔍 DEBUG: Auth init complete. Status: $_status');
    }
  }

  // Register user
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = RegisterRequest(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );

      final response = await ApiService.register(request);

      if (response.success) {
        _status = AuthStatus.emailVerificationRequired;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Registration failed. Please try again.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Login user
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      final request = LoginRequest(email: email, password: password);
      final response = await ApiService.login(request);

      if (response.success && response.user != null) {
        _user = response.user;
        _status = AuthStatus.authenticated;
        _setLoading(false);
        return true;
      } else if (response.needsEmailVerification == true) {
        _status = AuthStatus.emailVerificationRequired;
        _setError('Please verify your email before logging in.');
        _setLoading(false);
        return false;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Login failed. Please check your credentials.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    _setLoading(true);

    try {
      await ApiService.logout();
    } catch (e) {
      print('Logout error: $e');
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _clearError();
      _setLoading(false);
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.forgotPassword(email);
      _setLoading(false);

      if (!response.success) {
        _setError(response.message);
      }

      return response.success;
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to send password reset email.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Forgot password with OTP
  Future<bool> forgotPasswordOTP(String email) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.forgotPasswordOTP(email);
      _setLoading(false);

      if (!response.success) {
        _setError(response.message);
      }

      return response.success;
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to send OTP.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Reset password with OTP
  Future<bool> resetPasswordOTP({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.resetPasswordOTP(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      _setLoading(false);

      if (!response.success) {
        _setError(response.message);
      }

      return response.success;
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to reset password.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Resend email verification
  Future<bool> resendVerification(String email) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.resendVerification(email);
      _setLoading(false);

      if (!response.success) {
        _setError(response.message);
      }

      return response.success;
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to resend verification email.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? bio,
    DateTime? dateOfBirth,
    String? currency,
    String? defaultSplitMethod,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = UpdateProfileRequest(
        name: name,
        phone: phone,
        bio: bio,
        dateOfBirth: dateOfBirth,
        currency: currency,
        defaultSplitMethod: defaultSplitMethod,
      );

      final response = await ApiService.updateProfile(request);

      if (response.success && response.data != null) {
        _user = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to update profile.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await ApiService.changePassword(request);
      _setLoading(false);

      if (!response.success) {
        _setError(response.message);
      }

      return response.success;
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to change password.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Update notification settings
  Future<bool> updateNotificationSettings(
    UserNotifications notifications,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.updateSettings(
        notifications: notifications,
      );

      if (response.success && response.data != null) {
        _user = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to update notification settings.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Update app settings
  Future<bool> updateAppSettings(UserSettings settings) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.updateSettings(settings: settings);

      if (response.success && response.data != null) {
        _user = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _setError(e.userFriendlyMessage);
      } else {
        _setError('Failed to update app settings.');
      }
      _setLoading(false);
      return false;
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    if (_status != AuthStatus.authenticated) return;

    try {
      final response = await ApiService.getMe();
      if (response.success && response.data != null) {
        _user = response.data;
        notifyListeners();
      }
    } catch (e) {
      print('Failed to refresh user data: $e');
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _clearError();
  }

  // Check API health
  Future<bool> checkApiConnection() async {
    return await ApiService.checkApiHealth();
  }
}
