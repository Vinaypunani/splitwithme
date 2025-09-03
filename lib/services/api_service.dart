import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/api_models.dart';

class ApiService {
  static const String _baseUrl =
      'http://10.190.122.211:3000/api'; // Real device - your computer's IP
  static const String _baseUrlIOS =
      'http://10.190.122.211:3000/api'; // Real device - your computer's IP

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Get base URL based on platform
  static String get baseUrl {
    if (Platform.isIOS) {
      return _baseUrlIOS;
    }
    return _baseUrl;
  }

  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';

  // Token management
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> setToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<void> setRefreshToken(String refreshToken) async {
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  static Future<void> clearTokens() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userKey);
  }

  static Future<void> saveUser(ApiUser user) async {
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  static Future<ApiUser?> getStoredUser() async {
    final userJson = await _storage.read(key: _userKey);
    if (userJson != null) {
      return ApiUser.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  // HTTP headers
  static Future<Map<String, String>> _getHeaders({
    bool includeAuth = true,
  }) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Error handling
  static ApiException _handleError(http.Response response) {
    try {
      final errorData = jsonDecode(response.body);
      return ApiException(
        message: errorData['message'] ?? 'An error occurred',
        statusCode: response.statusCode,
        errors: errorData['errors'] != null
            ? (errorData['errors'] as List)
                  .map((e) => ApiError.fromJson(e))
                  .toList()
            : null,
      );
    } catch (e) {
      return ApiException(
        message: 'Network error: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  // Generic API request method
  static Future<ApiResponse<T>> _makeRequest<T>(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool includeAuth = true,
    T Function(dynamic)? fromJsonT,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(includeAuth: includeAuth);

      http.Response response;

      switch (method.toLowerCase()) {
        case 'get':
          response = await http
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 30));
          break;
        case 'post':
          response = await http
              .post(
                uri,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(const Duration(seconds: 30));
          break;
        case 'put':
          response = await http
              .put(
                uri,
                headers: headers,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(const Duration(seconds: 30));
          break;
        case 'delete':
          response = await http
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 30));
          break;
        default:
          throw ApiException(message: 'Unsupported HTTP method: $method');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body);

        if (responseData is Map<String, dynamic>) {
          return ApiResponse.fromJson(responseData, fromJsonT);
        } else {
          throw ApiException(
            message:
                'Invalid response format: expected Map but got ${responseData.runtimeType}',
          );
        }
      } else {
        throw _handleError(response);
      }
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  // Authentication APIs
  static Future<ApiResponse<Map<String, dynamic>>> register(
    RegisterRequest request,
  ) async {
    return await _makeRequest<Map<String, dynamic>>(
      'POST',
      '/auth/register',
      body: request.toJson(),
      includeAuth: false,
    );
  }

  static Future<LoginResponse> login(LoginRequest request) async {
    try {
      final uri = Uri.parse('$baseUrl/auth/login');
      final headers = await _getHeaders(includeAuth: false);

      final response = await http
          .post(uri, headers: headers, body: jsonEncode(request.toJson()))
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      final loginResponse = LoginResponse.fromJson(responseData);

      if (response.statusCode == 200 && loginResponse.success) {
        // Save tokens and user data
        if (loginResponse.token != null) {
          await setToken(loginResponse.token!);
        }
        if (loginResponse.refreshToken != null) {
          await setRefreshToken(loginResponse.refreshToken!);
        }
        if (loginResponse.user != null) {
          await saveUser(loginResponse.user!);
        }
      }

      if (response.statusCode >= 400) {
        throw ApiException(
          message: loginResponse.message,
          statusCode: response.statusCode,
        );
      }

      return loginResponse;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(message: 'Login failed: ${e.toString()}');
    }
  }

  static Future<ApiResponse<void>> logout() async {
    try {
      await _makeRequest<void>('POST', '/auth/logout');
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      await clearTokens();
    }
    return ApiResponse<void>(success: true, message: 'Logged out successfully');
  }

  static Future<ApiResponse<ApiUser>> getMe() async {
    return await _makeRequest<ApiUser>(
      'GET',
      '/auth/me',
      fromJsonT: (json) => ApiUser.fromJson(json),
    );
  }

  static Future<ApiResponse<void>> forgotPassword(String email) async {
    return await _makeRequest<void>(
      'POST',
      '/auth/forgot-password',
      body: {'email': email},
      includeAuth: false,
    );
  }

  static Future<ApiResponse<void>> forgotPasswordOTP(String email) async {
    return await _makeRequest<void>(
      'POST',
      '/auth/forgot-password-otp',
      body: {'email': email},
      includeAuth: false,
    );
  }

  static Future<ApiResponse<void>> resetPasswordOTP({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    return await _makeRequest<void>(
      'POST',
      '/auth/reset-password-otp',
      body: {'email': email, 'otp': otp, 'newPassword': newPassword},
      includeAuth: false,
    );
  }

  static Future<ApiResponse<void>> resendVerification(String email) async {
    return await _makeRequest<void>(
      'POST',
      '/auth/resend-verification',
      body: {'email': email},
      includeAuth: false,
    );
  }

  static Future<ApiResponse<void>> changePassword(
    ChangePasswordRequest request,
  ) async {
    return await _makeRequest<void>(
      'PUT',
      '/auth/update-password',
      body: request.toJson(),
    );
  }

  // User APIs
  static Future<ApiResponse<ApiUser>> updateProfile(
    UpdateProfileRequest request,
  ) async {
    final response = await _makeRequest<ApiUser>(
      'PUT',
      '/users/profile',
      body: request.toJson(),
      fromJsonT: (json) => ApiUser.fromJson(json),
    );

    // Update stored user data
    if (response.success && response.data != null) {
      await saveUser(response.data!);
    }

    return response;
  }

  static Future<ApiResponse<ApiUser>> updateSettings({
    UserNotifications? notifications,
    UserSettings? settings,
  }) async {
    final body = <String, dynamic>{};
    if (notifications != null) {
      body['notifications'] = notifications.toJson();
    }
    if (settings != null) {
      body['settings'] = settings.toJson();
    }

    final response = await _makeRequest<ApiUser>(
      'PUT',
      '/users/settings',
      body: body,
      fromJsonT: (json) => ApiUser.fromJson(json),
    );

    // Update stored user data
    if (response.success && response.data != null) {
      await saveUser(response.data!);
    }

    return response;
  }

  static Future<ApiResponse<List<ApiUser>>> searchUsers(String query) async {
    return await _makeRequest<List<ApiUser>>(
      'GET',
      '/users/search?q=${Uri.encodeQueryComponent(query)}',
      fromJsonT: (json) =>
          (json as List).map((e) => ApiUser.fromJson(e)).toList(),
    );
  }

  static Future<ApiResponse<ApiUser>> getUserById(String userId) async {
    return await _makeRequest<ApiUser>(
      'GET',
      '/users/$userId',
      fromJsonT: (json) => ApiUser.fromJson(json),
    );
  }

  // Friend management
  static Future<ApiResponse<void>> sendFriendRequest(String userId) async {
    return await _makeRequest<void>('POST', '/users/friend-request/$userId');
  }

  static Future<ApiResponse<void>> respondToFriendRequest(
    String requestId,
    String status,
  ) async {
    return await _makeRequest<void>(
      'PUT',
      '/users/friend-request/$requestId',
      body: {'status': status},
    );
  }

  static Future<ApiResponse<List<dynamic>>> getFriendRequests() async {
    return await _makeRequest<List<dynamic>>(
      'GET',
      '/users/friend-requests',
      fromJsonT: (json) => json as List<dynamic>,
    );
  }

  static Future<ApiResponse<List<ApiUser>>> getFriends() async {
    return await _makeRequest<List<ApiUser>>(
      'GET',
      '/users/friends',
      fromJsonT: (json) =>
          (json as List).map((e) => ApiUser.fromJson(e)).toList(),
    );
  }

  static Future<ApiResponse<void>> removeFriend(String friendId) async {
    return await _makeRequest<void>('DELETE', '/users/friends/$friendId');
  }

  // Health check
  static Future<bool> checkApiHealth() async {
    try {
      final response = await _makeRequest<Map<String, dynamic>>(
        'GET',
        '/health',
        includeAuth: false,
      );
      return response.success;
    } catch (e) {
      return false;
    }
  }

  // Group APIs
  static Future<ApiResponse<List<ApiGroup>>> getGroups() async {
    return await _makeRequest<List<ApiGroup>>(
      'GET',
      '/groups',
      fromJsonT: (json) =>
          (json as List).map((group) => ApiGroup.fromJson(group)).toList(),
    );
  }

  static Future<ApiResponse<ApiGroup>> getGroup(String groupId) async {
    return await _makeRequest<ApiGroup>(
      'GET',
      '/groups/$groupId',
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  static Future<ApiResponse<ApiGroup>> createGroup(
    CreateGroupRequest request,
  ) async {
    return await _makeRequest<ApiGroup>(
      'POST',
      '/groups',
      body: request.toJson(),
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  static Future<ApiResponse<ApiGroup>> updateGroup(
    String groupId,
    Map<String, dynamic> updates,
  ) async {
    return await _makeRequest<ApiGroup>(
      'PUT',
      '/groups/$groupId',
      body: updates,
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  static Future<ApiResponse<void>> deleteGroup(String groupId) async {
    return await _makeRequest<void>('DELETE', '/groups/$groupId');
  }

  static Future<ApiResponse<ApiGroup>> addGroupMember(
    String groupId,
    String userId, {
    String role = 'member',
  }) async {
    return await _makeRequest<ApiGroup>(
      'POST',
      '/groups/$groupId/members',
      body: {'userId': userId, 'role': role},
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  static Future<ApiResponse<ApiGroup>> removeGroupMember(
    String groupId,
    String userId,
  ) async {
    return await _makeRequest<ApiGroup>(
      'DELETE',
      '/groups/$groupId/members/$userId',
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  static Future<ApiResponse<List<ApiExpense>>> getGroupExpenses(
    String groupId, {
    Map<String, dynamic>? params,
  }) async {
    String endpoint = '/groups/$groupId/expenses';
    if (params != null && params.isNotEmpty) {
      final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
      endpoint += '?$query';
    }

    return await _makeRequest<List<ApiExpense>>(
      'GET',
      endpoint,
      fromJsonT: (json) {
        if (json is List) {
          return json.map((expense) => ApiExpense.fromJson(expense)).toList();
        } else {
          // If json is not a List, return empty list
          print('⚠️ Expected List but got: ${json.runtimeType}');
          return <ApiExpense>[];
        }
      },
    );
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getGroupBalances(
    String groupId,
  ) async {
    return await _makeRequest<List<Map<String, dynamic>>>(
      'GET',
      '/groups/$groupId/balances',
      fromJsonT: (json) => (json as List).cast<Map<String, dynamic>>(),
    );
  }

  static Future<ApiResponse<ApiGroup>> joinGroupByInvite(
    String inviteCode,
  ) async {
    return await _makeRequest<ApiGroup>(
      'POST',
      '/groups/join/$inviteCode',
      fromJsonT: (json) => ApiGroup.fromJson(json),
    );
  }

  // Expense APIs
  static Future<ApiResponse<Map<String, dynamic>>> createExpense(
    CreateExpenseRequest request,
  ) async {
    return await _makeRequest<Map<String, dynamic>>(
      'POST',
      '/expenses',
      body: request.toJson(),
      fromJsonT: (json) => json as Map<String, dynamic>,
    );
  }

  static Future<ApiResponse<ApiExpense>> getExpense(String expenseId) async {
    return await _makeRequest<ApiExpense>(
      'GET',
      '/expenses/$expenseId',
      fromJsonT: (json) => ApiExpense.fromJson(json),
    );
  }

  static Future<ApiResponse<ApiExpense>> updateExpense(
    String expenseId,
    Map<String, dynamic> updates,
  ) async {
    return await _makeRequest<ApiExpense>(
      'PUT',
      '/expenses/$expenseId',
      body: updates,
      fromJsonT: (json) => ApiExpense.fromJson(json),
    );
  }

  static Future<ApiResponse<void>> deleteExpense(String expenseId) async {
    return await _makeRequest<void>('DELETE', '/expenses/$expenseId');
  }

  static Future<ApiResponse<ApiExpense>> markSplitPaid(
    String expenseId,
    String userId,
  ) async {
    return await _makeRequest<ApiExpense>(
      'PUT',
      '/expenses/$expenseId/splits/$userId/pay',
      fromJsonT: (json) => ApiExpense.fromJson(json),
    );
  }

  static Future<ApiResponse<List<ApiExpense>>> getUserExpenses({
    Map<String, dynamic>? params,
  }) async {
    String endpoint = '/expenses/user/expenses';
    if (params != null && params.isNotEmpty) {
      final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
      endpoint += '?$query';
    }

    return await _makeRequest<List<ApiExpense>>(
      'GET',
      endpoint,
      fromJsonT: (json) => (json as List)
          .map((expense) => ApiExpense.fromJson(expense))
          .toList(),
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> getExpenseStats({
    String? groupId,
    String period = '30',
  }) async {
    String endpoint = '/expenses/stats?period=$period';
    if (groupId != null) {
      endpoint += '&groupId=$groupId';
    }

    return await _makeRequest<Map<String, dynamic>>(
      'GET',
      endpoint,
      fromJsonT: (json) => Map<String, dynamic>.from(json),
    );
  }

  // User search APIs
  static Future<ApiResponse<List<ApiUser>>> getAllUsers({
    int limit = 50,
  }) async {
    return await _makeRequest<List<ApiUser>>(
      'GET',
      '/users/all?limit=$limit',
      fromJsonT: (json) =>
          (json as List).map((user) => ApiUser.fromJson(user)).toList(),
    );
  }
}

// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final List<ApiError>? errors;

  ApiException({required this.message, this.statusCode, this.errors});

  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode)';
  }

  String get userFriendlyMessage {
    // If we have specific field errors, show the first one
    if (errors != null && errors!.isNotEmpty) {
      return errors!.first.message;
    }

    // Otherwise, use the main message if available
    if (message.isNotEmpty) {
      return message;
    }

    // Fall back to status code specific messages
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Please log in again to continue.';
      case 403:
        return 'You don\'t have permission to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
