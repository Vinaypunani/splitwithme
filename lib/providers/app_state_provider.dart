import 'package:flutter/foundation.dart';

// Mock data models
class User {
  final String id;
  final String name;
  final String email;
  final String? avatar;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });
}

class Expense {
  final String id;
  final String description;
  final double amount;
  final String paidBy;
  final List<String> splitWith;
  final DateTime date;
  final String? category;
  final String? groupId;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.paidBy,
    required this.splitWith,
    required this.date,
    this.category,
    this.groupId,
  });
}

class Group {
  final String id;
  final String name;
  final List<String> members;
  final String? description;
  final DateTime createdAt;

  Group({
    required this.id,
    required this.name,
    required this.members,
    this.description,
    required this.createdAt,
  });
}

class Balance {
  final String userId;
  final double amount; // Positive = owed to you, Negative = you owe

  Balance({required this.userId, required this.amount});
}

class AppStateProvider extends ChangeNotifier {
  User? _currentUser;
  List<Expense> _expenses = [];
  List<Group> _groups = [];
  List<User> _friends = [];

  // Getters
  User? get currentUser => _currentUser;
  List<Expense> get expenses => _expenses;
  List<Group> get groups => _groups;
  List<User> get friends => _friends;

  // Initialize with mock data
  void initializeMockData() {
    _currentUser = User(id: '1', name: 'John Doe', email: 'john@example.com');

    _friends = [
      User(id: '2', name: 'Alice Smith', email: 'alice@example.com'),
      User(id: '3', name: 'Bob Johnson', email: 'bob@example.com'),
      User(id: '4', name: 'Carol Davis', email: 'carol@example.com'),
      User(id: '5', name: 'David Wilson', email: 'david@example.com'),
    ];

    _groups = [
      Group(
        id: '1',
        name: 'Roommates',
        members: ['1', '2', '3'],
        description: 'Apartment expenses',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Group(
        id: '2',
        name: 'Trip to Goa',
        members: ['1', '2', '4', '5'],
        description: 'Beach vacation expenses',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];

    _expenses = [
      Expense(
        id: '1',
        description: 'Grocery Shopping',
        amount: 120.50,
        paidBy: '1',
        splitWith: ['1', '2', '3'],
        date: DateTime.now().subtract(const Duration(days: 2)),
        category: 'Food',
        groupId: '1',
      ),
      Expense(
        id: '2',
        description: 'Uber to Airport',
        amount: 45.00,
        paidBy: '2',
        splitWith: ['1', '2', '4', '5'],
        date: DateTime.now().subtract(const Duration(days: 5)),
        category: 'Transport',
        groupId: '2',
      ),
      Expense(
        id: '3',
        description: 'Dinner at Restaurant',
        amount: 85.75,
        paidBy: '1',
        splitWith: ['1', '4'],
        date: DateTime.now().subtract(const Duration(days: 1)),
        category: 'Food',
      ),
      Expense(
        id: '4',
        description: 'Hotel Booking',
        amount: 250.00,
        paidBy: '4',
        splitWith: ['1', '2', '4', '5'],
        date: DateTime.now().subtract(const Duration(days: 10)),
        category: 'Accommodation',
        groupId: '2',
      ),
    ];

    notifyListeners();
  }

  // Calculate total balance
  double getTotalBalance() {
    double balance = 0.0;
    final currentUserId = _currentUser?.id ?? '';

    for (final expense in _expenses) {
      final splitAmount = expense.amount / expense.splitWith.length;

      if (expense.paidBy == currentUserId) {
        // You paid, others owe you
        balance += expense.amount - splitAmount;
      } else if (expense.splitWith.contains(currentUserId)) {
        // You owe your share
        balance -= splitAmount;
      }
    }

    return balance;
  }

  // Get balance with specific user
  double getBalanceWithUser(String userId) {
    double balance = 0.0;
    final currentUserId = _currentUser?.id ?? '';

    for (final expense in _expenses) {
      if (expense.splitWith.contains(userId) &&
          expense.splitWith.contains(currentUserId)) {
        final splitAmount = expense.amount / expense.splitWith.length;

        if (expense.paidBy == currentUserId) {
          balance += splitAmount;
        } else if (expense.paidBy == userId) {
          balance -= splitAmount;
        }
      }
    }

    return balance;
  }

  // Get user by ID
  User? getUserById(String id) {
    if (_currentUser?.id == id) return _currentUser;
    return _friends.firstWhere((user) => user.id == id);
  }

  // Get group by ID
  Group? getGroupById(String id) {
    return _groups.firstWhere((group) => group.id == id);
  }

  // Add expense
  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  // Add group
  void addGroup(Group group) {
    _groups.insert(0, group);
    notifyListeners();
  }

  // Get expenses for a group
  List<Expense> getExpensesForGroup(String groupId) {
    return _expenses.where((expense) => expense.groupId == groupId).toList();
  }

  // Get recent expenses (last 10)
  List<Expense> getRecentExpenses() {
    final sortedExpenses = List<Expense>.from(_expenses);
    sortedExpenses.sort((a, b) => b.date.compareTo(a.date));
    return sortedExpenses.take(10).toList();
  }
}
