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
    T Function(dynamic)? fromJsonT,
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

// Group Models
class ApiGroup {
  final String id;
  final String name;
  final String? description;
  final String? avatar;
  final String currency;
  final String category;
  final List<GroupMember> members;
  final List<String> expenses;
  final double totalExpenses;
  final bool isActive;
  final GroupSettings settings;
  final String? inviteCode;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApiGroup({
    required this.id,
    required this.name,
    this.description,
    this.avatar,
    required this.currency,
    required this.category,
    required this.members,
    required this.expenses,
    required this.totalExpenses,
    required this.isActive,
    required this.settings,
    this.inviteCode,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApiGroup.fromJson(Map<String, dynamic> json) {
    return ApiGroup(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      description: json['description'],
      avatar: json['avatar'],
      currency: json['currency'] ?? 'USD',
      category: json['category'] ?? 'other',
      members:
          (json['members'] as List?)
              ?.map((m) => GroupMember.fromJson(m))
              .toList() ??
          [],
      expenses:
          (json['expenses'] as List?)?.map((e) => e.toString()).toList() ?? [],
      totalExpenses: (json['totalExpenses'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      settings: GroupSettings.fromJson(json['settings'] ?? {}),
      inviteCode: json['inviteCode'],
      createdBy: json['createdBy'] is String
          ? json['createdBy']
          : json['createdBy']?['_id'] ?? json['createdBy']?['id'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'avatar': avatar,
      'currency': currency,
      'category': category,
      'members': members.map((m) => m.toJson()).toList(),
      'expenses': expenses,
      'totalExpenses': totalExpenses,
      'isActive': isActive,
      'settings': settings.toJson(),
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class GroupMember {
  final ApiUser user;
  final String role;
  final DateTime joinedAt;
  final bool isActive;

  GroupMember({
    required this.user,
    required this.role,
    required this.joinedAt,
    required this.isActive,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      user: ApiUser.fromJson(json['user']),
      role: json['role'] ?? 'member',
      joinedAt: DateTime.parse(json['joinedAt']),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'role': role,
      'joinedAt': joinedAt.toIso8601String(),
      'isActive': isActive,
    };
  }
}

class GroupSettings {
  final bool allowMemberInvites;
  final bool requireApprovalForExpenses;
  final String defaultSplitMethod;

  GroupSettings({
    required this.allowMemberInvites,
    required this.requireApprovalForExpenses,
    required this.defaultSplitMethod,
  });

  factory GroupSettings.fromJson(Map<String, dynamic> json) {
    return GroupSettings(
      allowMemberInvites: json['allowMemberInvites'] ?? true,
      requireApprovalForExpenses: json['requireApprovalForExpenses'] ?? false,
      defaultSplitMethod: json['defaultSplitMethod'] ?? 'equal',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'allowMemberInvites': allowMemberInvites,
      'requireApprovalForExpenses': requireApprovalForExpenses,
      'defaultSplitMethod': defaultSplitMethod,
    };
  }
}

// Expense Models
class ExpensePayer {
  final ApiUser user;
  final double amount;

  ExpensePayer({required this.user, required this.amount});

  factory ExpensePayer.fromJson(Map<String, dynamic> json) {
    return ExpensePayer(
      user: ApiUser.fromJson(json['user'] ?? {}),
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'user': user.id, 'amount': amount};
  }
}

class ApiExpense {
  final String id;
  final String description;
  final double amount;
  final String currency;
  final String category;
  final DateTime date;
  final List<ExpensePayer> paidBy; // Changed to list of payers
  final ApiGroup group;
  final String splitMethod;
  final List<ExpenseSplit> splits;
  final String? notes;
  final bool isActive;
  final bool isSettled;
  final DateTime? settledAt;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApiExpense({
    required this.id,
    required this.description,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.paidBy,
    required this.group,
    required this.splitMethod,
    required this.splits,
    this.notes,
    required this.isActive,
    required this.isSettled,
    this.settledAt,
    required this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApiExpense.fromJson(Map<String, dynamic> json) {
    return ApiExpense(
      id: json['_id'] ?? json['id'] ?? '',
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      category: json['category'] ?? 'other',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      paidBy: _parsePaidBy(json['paidBy']),
      group: json['group'] is String
          ? ApiGroup(
              id: json['group'],
              name: 'Loading...',
              members: [],
              expenses: [],
              totalExpenses: 0,
              currency: 'USD',
              category: 'other',
              createdBy: '',
              isActive: true,
              settings: GroupSettings(
                allowMemberInvites: true,
                requireApprovalForExpenses: false,
                defaultSplitMethod: 'equal',
              ),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            )
          : ApiGroup.fromJson(json['group'] ?? {}),
      splitMethod: json['splitMethod'] ?? 'equal',
      splits:
          (json['splits'] as List?)
              ?.map((s) => ExpenseSplit.fromJson(s))
              .toList() ??
          [],
      notes: json['notes'],
      isActive: json['isActive'] ?? true,
      isSettled: json['isSettled'] ?? false,
      settledAt: json['settledAt'] != null
          ? DateTime.parse(json['settledAt'])
          : null,
      createdBy: json['createdBy'] is String
          ? json['createdBy']
          : (json['createdBy']?['_id'] ??
                json['createdBy']?['id'] ??
                'unknown'),
      updatedBy: json['updatedBy'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  // Helper method to parse paidBy (handles both single user and array of payers)
  static List<ExpensePayer> _parsePaidBy(dynamic paidByData) {
    if (paidByData == null) return [];

    if (paidByData is List) {
      // New format: array of payers
      return paidByData.map((payer) => ExpensePayer.fromJson(payer)).toList();
    } else if (paidByData is Map<String, dynamic>) {
      // Legacy format: single user object
      return [
        ExpensePayer(
          user: ApiUser.fromJson(paidByData),
          amount: 0, // Amount not specified in legacy format
        ),
      ];
    } else {
      // Unknown format
      return [];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'currency': currency,
      'category': category,
      'date': date.toIso8601String(),
      'paidBy': paidBy.map((p) => p.toJson()).toList(),
      'group': group.toJson(),
      'splitMethod': splitMethod,
      'splits': splits.map((s) => s.toJson()).toList(),
      'notes': notes,
      'isActive': isActive,
      'isSettled': isSettled,
      'settledAt': settledAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class ExpenseSplit {
  final ApiUser user;
  final double amount;
  final double percentage;
  final int shares;
  final double adjustment;
  final bool isIncluded;
  final bool isExcluded;
  final String? splitReason;
  final double netAmount;
  final bool isPaid;
  final DateTime? paidAt;

  ExpenseSplit({
    required this.user,
    required this.amount,
    this.percentage = 0.0,
    this.shares = 1,
    this.adjustment = 0.0,
    this.isIncluded = true,
    this.isExcluded = false,
    this.splitReason,
    this.netAmount = 0.0,
    this.isPaid = false,
    this.paidAt,
  });

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) {
    return ExpenseSplit(
      user: ApiUser.fromJson(json['user'] ?? {}),
      amount: (json['amount'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
      shares: (json['shares'] ?? 1).toInt(),
      adjustment: (json['adjustment'] ?? 0).toDouble(),
      isIncluded: json['isIncluded'] ?? true,
      isExcluded: json['isExcluded'] ?? false,
      splitReason: json['splitReason'],
      netAmount: (json['netAmount'] ?? 0).toDouble(),
      isPaid: json['isPaid'] ?? false,
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.id,
      'amount': amount,
      'percentage': percentage,
      'shares': shares,
      'adjustment': adjustment,
      'isIncluded': isIncluded,
      'isExcluded': isExcluded,
      'splitReason': splitReason,
      'netAmount': netAmount,
      'isPaid': isPaid,
      'paidAt': paidAt?.toIso8601String(),
    };
  }
}

// Request Models
class CreateGroupRequest {
  final String name;
  final String? description;
  final String? currency;
  final String? category;
  final List<String>? members;

  CreateGroupRequest({
    required this.name,
    this.description,
    this.currency,
    this.category,
    this.members,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'name': name};

    if (description != null && description!.isNotEmpty) {
      data['description'] = description;
    }
    if (currency != null) {
      data['currency'] = currency;
    }
    if (category != null) {
      data['category'] = category;
    }
    if (members != null && members!.isNotEmpty) {
      data['members'] = members;
    }

    return data;
  }
}

class CreateExpenseRequest {
  final String description;
  final double amount;
  final String currency;
  final String category;
  final String group;
  final dynamic
  paidBy; // Can be String (legacy) or List<Map<String, dynamic>> (new)
  final String splitMethod;
  final List<Map<String, dynamic>> splits;
  final String? notes;
  final DateTime? date;

  CreateExpenseRequest({
    required this.description,
    required this.amount,
    required this.currency,
    required this.category,
    required this.group,
    required this.paidBy,
    required this.splitMethod,
    required this.splits,
    this.notes,
    this.date,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'description': description,
      'amount': amount,
      'currency': currency,
      'category': category,
      'group': group,
      'paidBy': paidBy,
      'splitMethod': splitMethod,
      'splits': splits,
    };

    if (notes != null && notes!.isNotEmpty) {
      data['notes'] = notes;
    }
    if (date != null) {
      data['date'] = date!.toIso8601String();
    }

    return data;
  }
}
