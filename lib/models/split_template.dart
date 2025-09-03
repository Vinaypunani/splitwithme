import '../screens/expense/advanced_split_screen.dart';
import 'api_models.dart';

class SplitTemplate {
  final String id;
  final String name;
  final String description;
  final AdvancedSplitMethod method;
  final List<SplitTemplateEntry> entries;
  final String category; // 'common', 'custom', 'recent'
  final DateTime createdAt;
  final bool isFavorite;

  SplitTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.method,
    required this.entries,
    this.category = 'custom',
    required this.createdAt,
    this.isFavorite = false,
  });

  factory SplitTemplate.fromJson(Map<String, dynamic> json) {
    return SplitTemplate(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      method: _parseMethod(json['method']),
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => SplitTemplateEntry.fromJson(e))
              .toList() ??
          [],
      category: json['category'] ?? 'custom',
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'method': method.toString().split('.').last,
      'entries': entries.map((e) => e.toJson()).toList(),
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  static AdvancedSplitMethod _parseMethod(String? method) {
    switch (method) {
      case 'equally':
        return AdvancedSplitMethod.equally;
      case 'unequally':
        return AdvancedSplitMethod.unequally;
      case 'byPercentages':
        return AdvancedSplitMethod.byPercentages;
      case 'byShares':
        return AdvancedSplitMethod.byShares;
      case 'byAdjustment':
        return AdvancedSplitMethod.byAdjustment;
      default:
        return AdvancedSplitMethod.equally;
    }
  }

  SplitTemplate copyWith({
    String? name,
    String? description,
    AdvancedSplitMethod? method,
    List<SplitTemplateEntry>? entries,
    String? category,
    bool? isFavorite,
  }) {
    return SplitTemplate(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      method: method ?? this.method,
      entries: entries ?? this.entries,
      category: category ?? this.category,
      createdAt: createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class SplitTemplateEntry {
  final String userRole; // 'payer', 'adult', 'child', 'student', etc.
  final double percentage;
  final int shares;
  final double fixedAmount;
  final bool isIncluded;

  SplitTemplateEntry({
    required this.userRole,
    this.percentage = 0.0,
    this.shares = 1,
    this.fixedAmount = 0.0,
    this.isIncluded = true,
  });

  factory SplitTemplateEntry.fromJson(Map<String, dynamic> json) {
    return SplitTemplateEntry(
      userRole: json['userRole'] ?? '',
      percentage: (json['percentage'] ?? 0.0).toDouble(),
      shares: json['shares'] ?? 1,
      fixedAmount: (json['fixedAmount'] ?? 0.0).toDouble(),
      isIncluded: json['isIncluded'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userRole': userRole,
      'percentage': percentage,
      'shares': shares,
      'fixedAmount': fixedAmount,
      'isIncluded': isIncluded,
    };
  }
}

// Predefined split templates
class SplitTemplates {
  static List<SplitTemplate> getCommonTemplates() {
    return [
      SplitTemplate(
        id: 'equal_split',
        name: 'Equal Split',
        description: 'Split equally among all members',
        method: AdvancedSplitMethod.equally,
        entries: [
          SplitTemplateEntry(
            userRole: 'member',
            percentage: 100.0,
            shares: 1,
            isIncluded: true,
          ),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),

      SplitTemplate(
        id: 'couples_split',
        name: 'Couples Split',
        description: 'Split 50-50 between couples',
        method: AdvancedSplitMethod.byPercentages,
        entries: [
          SplitTemplateEntry(
            userRole: 'couple1',
            percentage: 50.0,
            isIncluded: true,
          ),
          SplitTemplateEntry(
            userRole: 'couple2',
            percentage: 50.0,
            isIncluded: true,
          ),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),

      SplitTemplate(
        id: 'family_dinner',
        name: 'Family Dinner',
        description: 'Adults pay more, children pay less',
        method: AdvancedSplitMethod.byShares,
        entries: [
          SplitTemplateEntry(userRole: 'adult', shares: 2, isIncluded: true),
          SplitTemplateEntry(userRole: 'child', shares: 1, isIncluded: true),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),

      SplitTemplate(
        id: 'income_based',
        name: 'Income Based',
        description: 'Split based on income levels',
        method: AdvancedSplitMethod.byPercentages,
        entries: [
          SplitTemplateEntry(
            userRole: 'high_income',
            percentage: 40.0,
            isIncluded: true,
          ),
          SplitTemplateEntry(
            userRole: 'medium_income',
            percentage: 35.0,
            isIncluded: true,
          ),
          SplitTemplateEntry(
            userRole: 'low_income',
            percentage: 25.0,
            isIncluded: true,
          ),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),

      SplitTemplate(
        id: 'payer_exempt',
        name: 'Payer Exempt',
        description: 'Person who paid is exempt from splitting',
        method: AdvancedSplitMethod.equally,
        entries: [
          SplitTemplateEntry(
            userRole: 'payer',
            percentage: 0.0,
            shares: 0,
            isIncluded: false,
          ),
          SplitTemplateEntry(
            userRole: 'member',
            percentage: 100.0,
            shares: 1,
            isIncluded: true,
          ),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),

      SplitTemplate(
        id: 'tip_split',
        name: 'Tip Split',
        description: 'Split bill + 18% tip equally',
        method: AdvancedSplitMethod.byAdjustment,
        entries: [
          SplitTemplateEntry(
            userRole: 'member',
            percentage: 100.0,
            shares: 1,
            isIncluded: true,
          ),
        ],
        category: 'common',
        createdAt: DateTime.now(),
      ),
    ];
  }

  static SplitTemplate? getTemplateById(String id) {
    try {
      return getCommonTemplates().firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<SplitTemplate> getTemplatesByCategory(String category) {
    return getCommonTemplates()
        .where((template) => template.category == category)
        .toList();
  }

  static List<SplitTemplate> searchTemplates(String query) {
    final lowerQuery = query.toLowerCase();
    return getCommonTemplates().where((template) {
      return template.name.toLowerCase().contains(lowerQuery) ||
          template.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}

// Template application logic
class TemplateApplier {
  static List<Map<String, dynamic>> applySplitTemplate(
    SplitTemplate template,
    List<ApiUser> members,
    double totalAmount, {
    Map<String, String>? userRoles,
  }) {
    switch (template.method) {
      case AdvancedSplitMethod.equally:
        return _applyEqualTemplate(members, totalAmount);

      case AdvancedSplitMethod.byPercentages:
        return _applyPercentageTemplate(
          template,
          members,
          totalAmount,
          userRoles,
        );

      case AdvancedSplitMethod.byShares:
        return _applySharesTemplate(template, members, totalAmount, userRoles);

      case AdvancedSplitMethod.unequally:
      case AdvancedSplitMethod.byAdjustment:
        return _applyCustomTemplate(template, members, totalAmount, userRoles);

      case AdvancedSplitMethod.multiplePayers:
        // For multiple payers, default to equal split
        return _applyEqualTemplate(members, totalAmount);
    }
  }

  static List<Map<String, dynamic>> _applyEqualTemplate(
    List<ApiUser> members,
    double totalAmount,
  ) {
    final equalAmount = totalAmount / members.length;
    final equalPercentage = 100.0 / members.length;

    return members
        .map(
          (member) => {
            'user': member.id,
            'amount': equalAmount,
            'percentage': equalPercentage,
            'shares': 1,
          },
        )
        .toList();
  }

  static List<Map<String, dynamic>> _applyPercentageTemplate(
    SplitTemplate template,
    List<ApiUser> members,
    double totalAmount,
    Map<String, String>? userRoles,
  ) {
    final splits = <Map<String, dynamic>>[];

    for (final member in members) {
      final userRole = userRoles?[member.id] ?? 'member';
      final entry = template.entries.firstWhere(
        (e) => e.userRole == userRole,
        orElse: () => template.entries.first,
      );

      if (entry.isIncluded) {
        splits.add({
          'user': member.id,
          'amount': (totalAmount * entry.percentage) / 100.0,
          'percentage': entry.percentage,
          'shares': entry.shares,
        });
      }
    }

    return splits;
  }

  static List<Map<String, dynamic>> _applySharesTemplate(
    SplitTemplate template,
    List<ApiUser> members,
    double totalAmount,
    Map<String, String>? userRoles,
  ) {
    final splits = <Map<String, dynamic>>[];
    int totalShares = 0;

    // Calculate total shares
    for (final member in members) {
      final userRole = userRoles?[member.id] ?? 'member';
      final entry = template.entries.firstWhere(
        (e) => e.userRole == userRole,
        orElse: () => template.entries.first,
      );

      if (entry.isIncluded) {
        totalShares += entry.shares;
      }
    }

    if (totalShares == 0) return _applyEqualTemplate(members, totalAmount);

    final amountPerShare = totalAmount / totalShares;

    for (final member in members) {
      final userRole = userRoles?[member.id] ?? 'member';
      final entry = template.entries.firstWhere(
        (e) => e.userRole == userRole,
        orElse: () => template.entries.first,
      );

      if (entry.isIncluded) {
        final memberAmount = amountPerShare * entry.shares;
        splits.add({
          'user': member.id,
          'amount': memberAmount,
          'percentage': (memberAmount / totalAmount) * 100.0,
          'shares': entry.shares,
        });
      }
    }

    return splits;
  }

  static List<Map<String, dynamic>> _applyCustomTemplate(
    SplitTemplate template,
    List<ApiUser> members,
    double totalAmount,
    Map<String, String>? userRoles,
  ) {
    // For custom templates, start with equal split and let user modify
    return _applyEqualTemplate(members, totalAmount);
  }
}
