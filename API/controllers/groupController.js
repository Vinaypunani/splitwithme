const Group = require('../models/Group');
const User = require('../models/User');
const Expense = require('../models/Expense');
const mongoose = require('mongoose');

// @desc    Get all groups for a user
// @route   GET /api/groups
// @access  Private
exports.getGroups = async (req, res, next) => {
  try {
    const groups = await Group.findByUser(req.user.id);
    
    res.status(200).json({
      success: true,
      count: groups.length,
      data: groups
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get single group
// @route   GET /api/groups/:id
// @access  Private
exports.getGroup = async (req, res, next) => {
  try {
    const group = await Group.findById(req.params.id)
      .populate('members.user', 'name email avatar')
      .populate('createdBy', 'name email avatar')
      .populate({
        path: 'expenses',
        populate: {
          path: 'paidBy splits.user',
          select: 'name email avatar'
        }
      });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is a member
    const isMember = group.isMember(req.user.id);
    console.log(`✅ Group access: ${req.user.name} → "${group.name}" (Member: ${isMember})`);
    
    if (!isMember) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You are not a member of this group.'
      });
    }

    res.status(200).json({
      success: true,
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Create new group
// @route   POST /api/groups
// @access  Private
exports.createGroup = async (req, res, next) => {
  try {
    const { name, description, currency, category, members } = req.body;

    // Create group with creator as admin member
    const group = await Group.create({
      name,
      description,
      currency: currency || 'USD',
      category: category || 'other',
      createdBy: req.user.id,
      members: [{
        user: req.user.id,
        role: 'admin',
        joinedAt: new Date(),
        isActive: true
      }]
    });

    // Add other members if provided
    if (members && members.length > 0) {
      for (const memberId of members) {
        // Verify member exists and is not the creator
        if (memberId !== req.user.id.toString()) {
          const memberUser = await User.findById(memberId);
          if (memberUser) {
            group.members.push({
              user: memberId,
              role: 'member',
              joinedAt: new Date(),
              isActive: true
            });
          }
        }
      }
      await group.save();
    }

    // Populate the response
    await group.populate('members.user', 'name email avatar');
    await group.populate('createdBy', 'name email avatar');

    res.status(201).json({
      success: true,
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update group
// @route   PUT /api/groups/:id
// @access  Private
exports.updateGroup = async (req, res, next) => {
  try {
    let group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is admin
    if (!group.isAdmin(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. Only group admins can update group details.'
      });
    }

    const { name, description, currency, category } = req.body;

    group = await Group.findByIdAndUpdate(
      req.params.id,
      { name, description, currency, category },
      { new: true, runValidators: true }
    ).populate('members.user', 'name email avatar')
     .populate('createdBy', 'name email avatar');

    res.status(200).json({
      success: true,
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Delete group
// @route   DELETE /api/groups/:id
// @access  Private
exports.deleteGroup = async (req, res, next) => {
  try {
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is admin
    if (!group.isAdmin(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. Only group admins can delete the group.'
      });
    }

    // Check if group has expenses
    const expenseCount = await Expense.countDocuments({ group: req.params.id, isActive: true });
    if (expenseCount > 0) {
      return res.status(400).json({
        success: false,
        message: 'Cannot delete group with active expenses. Please settle all expenses first.'
      });
    }

    group.isActive = false;
    await group.save();

    res.status(200).json({
      success: true,
      message: 'Group deleted successfully'
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Add member to group
// @route   POST /api/groups/:id/members
// @access  Private
exports.addMember = async (req, res, next) => {
  try {
    const { userId, role = 'member' } = req.body;
    
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is admin or if group allows member invites
    if (!group.isAdmin(req.user.id) && !group.settings.allowMemberInvites) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You cannot add members to this group.'
      });
    }

    // Check if user exists
    const memberUser = await User.findById(userId);
    if (!memberUser) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Check if user is already a member
    if (group.isMember(userId)) {
      return res.status(400).json({
        success: false,
        message: 'User is already a member of this group'
      });
    }

    group.addMember(userId, role);
    await group.save();

    await group.populate('members.user', 'name email avatar');

    res.status(200).json({
      success: true,
      message: 'Member added successfully',
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Remove member from group
// @route   DELETE /api/groups/:id/members/:userId
// @access  Private
exports.removeMember = async (req, res, next) => {
  try {
    const { userId } = req.params;
    
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is admin or removing themselves
    if (!group.isAdmin(req.user.id) && req.user.id !== userId) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You can only remove yourself or be an admin.'
      });
    }

    // Check if user is a member
    if (!group.isMember(userId)) {
      return res.status(400).json({
        success: false,
        message: 'User is not a member of this group'
      });
    }

    // Check if user has unsettled expenses
    const unsettledExpenses = await Expense.find({
      group: req.params.id,
      'splits.user': userId,
      'splits.isPaid': false,
      isActive: true
    });

    if (unsettledExpenses.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Cannot remove member with unsettled expenses'
      });
    }

    group.removeMember(userId);
    await group.save();

    await group.populate('members.user', 'name email avatar');

    res.status(200).json({
      success: true,
      message: 'Member removed successfully',
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update member role
// @route   PUT /api/groups/:id/members/:userId
// @access  Private
exports.updateMemberRole = async (req, res, next) => {
  try {
    const { userId } = req.params;
    const { role } = req.body;
    
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is admin
    if (!group.isAdmin(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. Only admins can change member roles.'
      });
    }

    // Check if user is a member
    if (!group.isMember(userId)) {
      return res.status(400).json({
        success: false,
        message: 'User is not a member of this group'
      });
    }

    // Find and update member role
    const member = group.members.find(m => 
      m.user.toString() === userId && m.isActive
    );
    
    if (member) {
      member.role = role;
      await group.save();
    }

    await group.populate('members.user', 'name email avatar');

    res.status(200).json({
      success: true,
      message: 'Member role updated successfully',
      data: group
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get group expenses
// @route   GET /api/groups/:id/expenses
// @access  Private
exports.getGroupExpenses = async (req, res, next) => {
  try {
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is a member
    if (!group.isMember(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You are not a member of this group.'
      });
    }

    const { category, dateFrom, dateTo, page = 1, limit = 20 } = req.query;
    
    const options = {};
    if (category) options.category = category;
    if (dateFrom) options.dateFrom = new Date(dateFrom);
    if (dateTo) options.dateTo = new Date(dateTo);

    console.log(`📊 Getting expenses for group: ${req.params.id}`);
    const expenses = await Expense.findByGroup(req.params.id, options)
      .limit(limit * 1)
      .skip((page - 1) * limit);

    const total = await Expense.countDocuments({ 
      group: req.params.id, 
      isActive: true,
      ...(category && { category }),
      ...(dateFrom && { date: { $gte: new Date(dateFrom) } }),
      ...(dateTo && { date: { $lte: new Date(dateTo) } })
    });

    console.log(`✅ Found ${expenses.length} expenses for group ${req.params.id}`);

    res.status(200).json({
      success: true,
      count: expenses.length,
      total,
      page: parseInt(page),
      pages: Math.ceil(total / limit),
      data: expenses
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get group balances
// @route   GET /api/groups/:id/balances
// @access  Private
exports.getGroupBalances = async (req, res, next) => {
  try {
    const group = await Group.findById(req.params.id);

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    // Check if user is a member
    if (!group.isMember(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You are not a member of this group.'
      });
    }

    // Calculate balances
    const expenses = await Expense.find({ 
      group: req.params.id, 
      isActive: true 
    }).populate('paidBy splits.user', 'name email');

    const balances = {};
    const members = group.members.filter(m => m.isActive);

    // Initialize balances
    members.forEach(member => {
      balances[member.user._id] = {
        user: member.user,
        totalPaid: 0,
        totalOwed: 0,
        balance: 0
      };
    });

    // Calculate from expenses
    expenses.forEach(expense => {
      const paidById = expense.paidBy._id.toString();
      
      if (balances[paidById]) {
        balances[paidById].totalPaid += expense.amount;
      }

      expense.splits.forEach(split => {
        const userId = split.user._id.toString();
        if (balances[userId]) {
          balances[userId].totalOwed += split.amount;
        }
      });
    });

    // Calculate net balances
    Object.keys(balances).forEach(userId => {
      balances[userId].balance = balances[userId].totalPaid - balances[userId].totalOwed;
    });

    res.status(200).json({
      success: true,
      data: Object.values(balances)
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Join group by invite code
// @route   POST /api/groups/join/:inviteCode
// @access  Private
exports.joinGroupByInvite = async (req, res, next) => {
  try {
    const { inviteCode } = req.params;
    
    const group = await Group.findOne({ inviteCode, isActive: true });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Invalid invite code'
      });
    }

    // Check if user is already a member
    if (group.isMember(req.user.id)) {
      return res.status(400).json({
        success: false,
        message: 'You are already a member of this group'
      });
    }

    group.addMember(req.user.id, 'member');
    await group.save();

    await group.populate('members.user', 'name email avatar');
    await group.populate('createdBy', 'name email avatar');

    res.status(200).json({
      success: true,
      message: 'Successfully joined the group',
      data: group
    });
  } catch (error) {
    next(error);
  }
};
