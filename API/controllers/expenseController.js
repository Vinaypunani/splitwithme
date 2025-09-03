const Expense = require('../models/Expense');
const Group = require('../models/Group');
const User = require('../models/User');

// @desc    Create new expense
// @route   POST /api/expenses
// @access  Private
exports.createExpense = async (req, res, next) => {
  try {
    console.log('📝 Create Expense Request Body:', JSON.stringify(req.body, null, 2));
    
    const {
      description,
      amount,
      currency,
      category,
      group: groupId,
      paidBy,
      splitMethod,
      splits,
      notes
    } = req.body;

    // Verify group exists and user is a member
    const group = await Group.findById(groupId);
    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found'
      });
    }

    if (!group.isMember(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'You are not a member of this group'
      });
    }

    // Handle both legacy single payer and new multiple payers format
    let paidByArray = [];
    if (typeof paidBy === 'string') {
      // Legacy single payer format
      if (!group.isMember(paidBy)) {
        return res.status(400).json({
          success: false,
          message: 'Payer must be a member of the group'
        });
      }
      paidByArray = [{ user: paidBy, amount: amount }];
    } else if (Array.isArray(paidBy)) {
      // New multiple payers format
      for (const payer of paidBy) {
        if (!group.isMember(payer.user)) {
          return res.status(400).json({
            success: false,
            message: 'All payers must be members of the group'
          });
        }
      }
      paidByArray = paidBy;
    } else {
      return res.status(400).json({
        success: false,
        message: 'Invalid paidBy format'
      });
    }

    // Verify all split users are group members
    for (const split of splits) {
      if (!group.isMember(split.user)) {
        return res.status(400).json({
          success: false,
          message: 'All split users must be members of the group'
        });
      }
    }

    // Create expense
    const expense = new Expense({
      description,
      amount,
      currency: currency || group.currency,
      category: category || 'other',
      group: groupId,
      paidBy: paidByArray,
      splitMethod: splitMethod || 'equal',
      splits: splits, // Use the splits directly from frontend
      notes,
      createdBy: req.user.id
    });

    // Apply advanced split calculation logic based on method
    try {
      switch (splitMethod) {
        case 'equal':
          const userIds = splits.filter(s => s.isIncluded !== false).map(s => s.user);
          expense.calculateEqualSplits(userIds);
          break;
          
        case 'unequal':
          const userAmounts = {};
          splits.forEach(split => {
            if (split.isIncluded !== false) {
              userAmounts[split.user] = split.amount;
            }
          });
          expense.calculateUnequalSplits(userAmounts);
          break;
          
        case 'percentage':
          const userPercentages = {};
          splits.forEach(split => {
            if (split.isIncluded !== false) {
              userPercentages[split.user] = split.percentage;
            }
          });
          expense.calculatePercentageSplits(userPercentages);
          break;
          
        case 'shares':
          const userShares = {};
          splits.forEach(split => {
            if (split.isIncluded !== false) {
              userShares[split.user] = split.shares || 1;
            }
          });
          expense.calculateShareSplits(userShares);
          break;
          
        case 'multiple_payers':
          const participants = splits.filter(s => s.isIncluded !== false).map(s => s.user);
          expense.calculateMultiplePayerSplits(paidByArray, participants);
          break;
          
        case 'adjustment':
          const adjustments = {};
          splits.forEach(split => {
            if (split.adjustment !== undefined) {
              adjustments[split.user] = split.adjustment;
            }
          });
          // Start with equal split, then apply adjustments
          const allUserIds = splits.filter(s => s.isIncluded !== false).map(s => s.user);
          expense.calculateEqualSplits(allUserIds);
          expense.applyAdjustments(adjustments);
          break;
          
        default:
          // Use provided splits as-is
          expense.splits = splits;
          break;
      }
    } catch (error) {
      return res.status(400).json({
        success: false,
        message: error.message
      });
    }

    await expense.save();

    // Update group total expenses
    group.totalExpenses += amount;
    await group.save();

    // Populate response
    await expense.populate('paidBy.user', 'name email avatar');
    await expense.populate('splits.user', 'name email avatar');
    await expense.populate('group', 'name');

    res.status(201).json({
      success: true,
      data: expense
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get expense by ID
// @route   GET /api/expenses/:id
// @access  Private
exports.getExpense = async (req, res, next) => {
  try {
    const expense = await Expense.findById(req.params.id)
      .populate('paidBy.user', 'name email avatar')
      .populate('splits.user', 'name email avatar')
      .populate('group', 'name members')
      .populate('createdBy', 'name email');

    if (!expense) {
      return res.status(404).json({
        success: false,
        message: 'Expense not found'
      });
    }

    // Check if user is involved in this expense (member of the group)
    const group = await Group.findById(expense.group._id);
    if (!group.isMember(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    res.status(200).json({
      success: true,
      data: expense
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update expense
// @route   PUT /api/expenses/:id
// @access  Private
exports.updateExpense = async (req, res, next) => {
  try {
    let expense = await Expense.findById(req.params.id);

    if (!expense) {
      return res.status(404).json({
        success: false,
        message: 'Expense not found'
      });
    }

    // Check if user is the creator or group admin
    const group = await Group.findById(expense.group);
    if (expense.createdBy.toString() !== req.user.id && !group.isAdmin(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You can only update expenses you created or be a group admin.'
      });
    }

    const {
      description,
      amount,
      category,
      splitMethod,
      splits,
      notes
    } = req.body;

    // Update basic fields
    if (description) expense.description = description;
    if (amount) expense.amount = amount;
    if (category) expense.category = category;
    if (notes !== undefined) expense.notes = notes;
    if (splitMethod) expense.splitMethod = splitMethod;

    expense.updatedBy = req.user.id;

    // Recalculate splits if amount or method changed
    if (amount || splitMethod || splits) {
      if (splitMethod === 'equal') {
        const userIds = splits ? splits.map(s => s.user) : expense.splits.map(s => s.user);
        expense.calculateEqualSplits(userIds);
      } else if (splitMethod === 'percentage' && splits) {
        expense.calculatePercentageSplits(splits);
      } else if (splitMethod === 'amount' && splits) {
        expense.calculateAmountSplits(splits);
      } else if (splitMethod === 'shares' && splits) {
        expense.calculateShareSplits(splits);
      }
    }

    await expense.save();

    // Populate response
    await expense.populate('paidBy.user', 'name email avatar');
    await expense.populate('splits.user', 'name email avatar');
    await expense.populate('group', 'name');

    res.status(200).json({
      success: true,
      data: expense
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Delete expense
// @route   DELETE /api/expenses/:id
// @access  Private
exports.deleteExpense = async (req, res, next) => {
  try {
    const expense = await Expense.findById(req.params.id);

    if (!expense) {
      return res.status(404).json({
        success: false,
        message: 'Expense not found'
      });
    }

    // Check if user is the creator or group admin
    const group = await Group.findById(expense.group);
    if (expense.createdBy.toString() !== req.user.id && !group.isAdmin(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied. You can only delete expenses you created or be a group admin.'
      });
    }

    // Soft delete
    expense.isActive = false;
    expense.updatedBy = req.user.id;
    await expense.save();

    // Update group total expenses
    group.totalExpenses -= expense.amount;
    await group.save();

    res.status(200).json({
      success: true,
      message: 'Expense deleted successfully'
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Mark split as paid
// @route   PUT /api/expenses/:id/splits/:userId/pay
// @access  Private
exports.markSplitPaid = async (req, res, next) => {
  try {
    const { id, userId } = req.params;
    
    const expense = await Expense.findById(id);

    if (!expense) {
      return res.status(404).json({
        success: false,
        message: 'Expense not found'
      });
    }

    // Check if user is involved (payer or the user whose split is being marked)
    const group = await Group.findById(expense.group);
    if (!group.isMember(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    // Only the payers or the user themselves can mark as paid
    const isUserPayer = expense.paidBy.some(payer => payer.user.toString() === req.user.id);
    if (!isUserPayer && userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'You can only mark your own splits as paid or be a payer'
      });
    }

    expense.markSplitPaid(userId);
    expense.checkIfSettled();
    expense.updatedBy = req.user.id;
    
    await expense.save();

    await expense.populate('paidBy.user', 'name email avatar');
    await expense.populate('splits.user', 'name email avatar');

    res.status(200).json({
      success: true,
      message: 'Split marked as paid',
      data: expense
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get user's expenses
// @route   GET /api/expenses/user
// @access  Private
exports.getUserExpenses = async (req, res, next) => {
  try {
    const { page = 1, limit = 20, category, settled } = req.query;
    
    let query = {
      $or: [
        { 'paidBy.user': req.user.id },
        { 'splits.user': req.user.id }
      ],
      isActive: true
    };

    if (category) {
      query.category = category;
    }

    if (settled !== undefined) {
      query.isSettled = settled === 'true';
    }

    const expenses = await Expense.find(query)
      .populate('paidBy', 'name email avatar')
      .populate('group', 'name avatar')
      .populate('splits.user', 'name email avatar')
      .sort({ date: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit);

    const total = await Expense.countDocuments(query);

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

// @desc    Get expense statistics
// @route   GET /api/expenses/stats
// @access  Private
exports.getExpenseStats = async (req, res, next) => {
  try {
    const { groupId, period = '30' } = req.query;
    
    const dateFrom = new Date();
    dateFrom.setDate(dateFrom.getDate() - parseInt(period));

    let matchQuery = {
      isActive: true,
      date: { $gte: dateFrom }
    };

    if (groupId) {
      matchQuery.group = groupId;
      
      // Verify user is member of the group
      const group = await Group.findById(groupId);
      if (!group || !group.isMember(req.user.id)) {
        return res.status(403).json({
          success: false,
          message: 'Access denied'
        });
      }
    } else {
      // Get stats for user's expenses across all groups
      matchQuery.$or = [
        { paidBy: req.user.id },
        { 'splits.user': req.user.id }
      ];
    }

    const stats = await Expense.aggregate([
      { $match: matchQuery },
      {
        $group: {
          _id: null,
          totalExpenses: { $sum: 1 },
          totalAmount: { $sum: '$amount' },
          avgAmount: { $avg: '$amount' },
          categorySummary: {
            $push: {
              category: '$category',
              amount: '$amount'
            }
          }
        }
      }
    ]);

    // Category breakdown
    const categoryStats = await Expense.aggregate([
      { $match: matchQuery },
      {
        $group: {
          _id: '$category',
          count: { $sum: 1 },
          total: { $sum: '$amount' }
        }
      },
      { $sort: { total: -1 } }
    ]);

    res.status(200).json({
      success: true,
      data: {
        summary: stats[0] || {
          totalExpenses: 0,
          totalAmount: 0,
          avgAmount: 0
        },
        categoryBreakdown: categoryStats
      }
    });
  } catch (error) {
    next(error);
  }
};
