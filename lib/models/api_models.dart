// API Response Models for SplitWithMe Backend Integration

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final List<ApiError>? errors;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
      errors: json['errors'] != null
          ? (json['errors'] as List).map((e) => ApiError.fromJson(e)).toList()
          : null,
    );
  }
}

class ApiError {
  final String field;
  final String message;
  final String? value;

  ApiError({required this.field, required this.message, this.value});

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      field: json['field'] ?? '',
      message: json['message'] ?? '',
      value: json['value']?.toString(),
    );
  }
}

class ApiUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String? bio;
  final DateTime? dateOfBirth;
  final String currency;
  final String defaultSplitMethod;
  final double totalOwed;
  final double totalOwing;
  final double netBalance;
  final bool isActive;
  final bool isEmailVerified;
  final DateTime? lastLogin;
  final List<String> friends;
  final List<String> groups;
  final UserNotifications notifications;
  final UserSettings settings;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApiUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.bio,
    this.dateOfBirth,
    required this.currency,
    required this.defaultSplitMethod,
    required this.totalOwed,
    required this.totalOwing,
    required this.netBalance,
    required this.isActive,
    required this.isEmailVerified,
    this.lastLogin,
    required this.friends,
    required this.groups,
    required this.notifications,
    required this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      bio: json['bio'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      currency: json['currency'] ?? 'USD',
      defaultSplitMethod: json['defaultSplitMethod'] ?? 'equal',
      totalOwed: (json['totalOwed'] ?? 0).toDouble(),
      totalOwing: (json['totalOwing'] ?? 0).toDouble(),
      netBalance: (json['netBalance'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      isEmailVerified: json['isEmailVerified'] ?? false,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      friends: List<String>.from(json['friends'] ?? []),
      groups: List<String>.from(json['groups'] ?? []),
      notifications: UserNotifications.fromJson(json['notifications'] ?? {}),
      settings: UserSettings.fromJson(json['settings'] ?? {}),
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'bio': bio,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'currency': currency,
      'defaultSplitMethod': defaultSplitMethod,
      'totalOwed': totalOwed,
      'totalOwing': totalOwing,
      'netBalance': netBalance,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'lastLogin': lastLogin?.toIso8601String(),
      'friends': friends,
      'groups': groups,
      'notifications': notifications.toJson(),
      'settings': settings.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class UserNotifications {
  final bool email;
  final bool push;
  final bool expenseReminders;
  final bool weeklyReports;

  UserNotifications({
    required this.email,
    required this.push,
    required this.expenseReminders,
    required this.weeklyReports,
  });

  factory UserNotifications.fromJson(Map<String, dynamic> json) {
    return UserNotifications(
      email: json['email'] ?? true,
      push: json['push'] ?? true,
      expenseReminders: json['expenseReminders'] ?? true,
      weeklyReports: json['weeklyReports'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'push': push,
      'expenseReminders': expenseReminders,
      'weeklyReports': weeklyReports,
    };
  }
}

class UserSettings {
  final String theme;
  final String language;
  final String timezone;

  UserSettings({
    required this.theme,
    required this.language,
    required this.timezone,
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      theme: json['theme'] ?? 'system',
      language: json['language'] ?? 'en',
      timezone: json['timezone'] ?? 'UTC',
    );
  }

  Map<String, dynamic> toJson() {
    return {'theme': theme, 'language': language, 'timezone': timezone};
  }
}

class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final String? refreshToken;
  final ApiUser? user;
  final bool? needsEmailVerification;

  LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.refreshToken,
    this.user,
    this.needsEmailVerification,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: json['token'],
      refreshToken: json['refreshToken'],
      user: json['user'] != null ? ApiUser.fromJson(json['user']) : null,
      needsEmailVerification: json['needsEmailVerification'],
    );
  }
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String? phone;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      if (phone != null) 'phone': phone,
    };
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {'email': email, 'password': password};
  }
}

class UpdateProfileRequest {
  final String? name;
  final String? phone;
  final String? bio;
  final DateTime? dateOfBirth;
  final String? currency;
  final String? defaultSplitMethod;

  UpdateProfileRequest({
    this.name,
    this.phone,
    this.bio,
    this.dateOfBirth,
    this.currency,
    this.defaultSplitMethod,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (bio != null) data['bio'] = bio;
    if (dateOfBirth != null)
      data['dateOfBirth'] = dateOfBirth!.toIso8601String();
    if (currency != null) data['currency'] = currency;
    if (defaultSplitMethod != null)
      data['defaultSplitMethod'] = defaultSplitMethod;
    return data;
  }
}

class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };
  }
}
