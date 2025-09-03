import 'package:flutter/foundation.dart';
import '../models/api_models.dart';
import '../services/api_service.dart';

enum GroupStatus { loading, loaded, error }

class GroupProvider with ChangeNotifier {
  List<ApiGroup> _groups = [];
  ApiGroup? _currentGroup;
  List<ApiExpense> _currentGroupExpenses = [];
  List<Map<String, dynamic>> _currentGroupBalances = [];
  GroupStatus _status = GroupStatus.loading;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  List<ApiGroup> get groups => _groups;
  ApiGroup? get currentGroup => _currentGroup;
  List<ApiExpense> get currentGroupExpenses => _currentGroupExpenses;
  List<Map<String, dynamic>> get currentGroupBalances => _currentGroupBalances;
  GroupStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  // Load all user's groups
  Future<void> loadGroups() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getGroups();

      if (response.success && response.data != null) {
        _groups = response.data!;
        _status = GroupStatus.loaded;
      } else {
        _setError(response.message ?? 'Failed to load groups');
      }
    } catch (e) {
      _setError('Failed to load groups: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get specific group details
  Future<void> loadGroup(String groupId) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.getGroup(groupId);

      if (response.success && response.data != null) {
        _currentGroup = response.data!;

        // Also load group expenses and balances
        await Future.wait([
          loadGroupExpenses(groupId),
          loadGroupBalances(groupId),
        ]);
      } else {
        _setError(response.message ?? 'Group not found');
      }
    } catch (e) {
      _setError('Failed to load group: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load group expenses
  Future<void> loadGroupExpenses(
    String groupId, {
    Map<String, dynamic>? filters,
  }) async {
    try {
      print('🔄 Loading expenses for group: $groupId');
      final response = await ApiService.getGroupExpenses(
        groupId,
        params: filters,
      );

      print(
        '📊 Group expenses response: Success=${response.success}, Data count=${response.data?.length ?? 0}',
      );

      if (response.success && response.data != null) {
        _currentGroupExpenses = response.data!;
        print('✅ Loaded ${_currentGroupExpenses.length} expenses for group');
        notifyListeners();
      } else {
        print('❌ Failed to load group expenses: ${response.message}');
        if (response.message.contains('Not authorized')) {
          print('🔐 Authentication issue - user may need to re-login');
        }
        _currentGroupExpenses = [];
        notifyListeners();
      }
    } catch (e) {
      print('💥 Error loading group expenses: $e');
      _currentGroupExpenses = [];
      notifyListeners();
    }
  }

  // Load group balances
  Future<void> loadGroupBalances(String groupId) async {
    try {
      final response = await ApiService.getGroupBalances(groupId);

      if (response.success && response.data != null) {
        _currentGroupBalances = response.data!;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading group balances: $e');
    }
  }

  // Create new group
  Future<bool> createGroup({
    required String name,
    String? description,
    String? currency,
    String? category,
    List<String>? members,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = CreateGroupRequest(
        name: name,
        description: description,
        currency: currency,
        category: category,
        members: members,
      );

      final response = await ApiService.createGroup(request);

      if (response.success && response.data != null) {
        _groups.insert(0, response.data!); // Add to beginning of list
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to create group: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update group
  Future<bool> updateGroup(String groupId, Map<String, dynamic> updates) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.updateGroup(groupId, updates);

      if (response.success && response.data != null) {
        // Update in groups list
        final index = _groups.indexWhere((g) => g.id == groupId);
        if (index != -1) {
          _groups[index] = response.data!;
        }

        // Update current group if it's the same
        if (_currentGroup?.id == groupId) {
          _currentGroup = response.data!;
        }

        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to update group: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete group
  Future<bool> deleteGroup(String groupId) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.deleteGroup(groupId);

      if (response.success) {
        _groups.removeWhere((g) => g.id == groupId);

        // Clear current group if it's the deleted one
        if (_currentGroup?.id == groupId) {
          _currentGroup = null;
          _currentGroupExpenses.clear();
          _currentGroupBalances.clear();
        }

        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete group: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add member to group
  Future<bool> addMember(
    String groupId,
    String userId, {
    String role = 'member',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.addGroupMember(
        groupId,
        userId,
        role: role,
      );

      if (response.success && response.data != null) {
        // Update in groups list
        final index = _groups.indexWhere((g) => g.id == groupId);
        if (index != -1) {
          _groups[index] = response.data!;
        }

        // Update current group if it's the same
        if (_currentGroup?.id == groupId) {
          _currentGroup = response.data!;
        }

        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to add member: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Remove member from group
  Future<bool> removeMember(String groupId, String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.removeGroupMember(groupId, userId);

      if (response.success && response.data != null) {
        // Update in groups list
        final index = _groups.indexWhere((g) => g.id == groupId);
        if (index != -1) {
          _groups[index] = response.data!;
        }

        // Update current group if it's the same
        if (_currentGroup?.id == groupId) {
          _currentGroup = response.data!;
        }

        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to remove member: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Join group by invite code
  Future<bool> joinGroupByInvite(String inviteCode) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.joinGroupByInvite(inviteCode);

      if (response.success && response.data != null) {
        _groups.insert(0, response.data!); // Add to beginning of list
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to join group: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get group by ID from loaded groups
  ApiGroup? getGroupById(String groupId) {
    try {
      return _groups.firstWhere((group) => group.id == groupId);
    } catch (e) {
      return null;
    }
  }

  // Clear current group data
  void clearCurrentGroup() {
    _currentGroup = null;
    _currentGroupExpenses.clear();
    _currentGroupBalances.clear();
    notifyListeners();
  }

  // Refresh groups
  Future<void> refreshGroups() async {
    await loadGroups();
  }

  // Refresh current group
  Future<void> refreshCurrentGroup() async {
    if (_currentGroup != null) {
      await loadGroup(_currentGroup!.id);
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) {
      _status = GroupStatus.loading;
    }
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = GroupStatus.error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Initialize groups on app start
  Future<void> initializeGroups() async {
    await loadGroups();
  }
}
