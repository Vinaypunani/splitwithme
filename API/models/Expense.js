const mongoose = require('mongoose');

const expenseSchema = new mongoose.Schema({
  description: {
    type: String,
    required: [true, 'Expense description is required'],
    trim: true,
    maxlength: [100, 'Description cannot exceed 100 characters']
  },
  amount: {
    type: Number,
    required: [true, 'Expense amount is required'],
    min: [0.01, 'Amount must be greater than 0']
  },
  currency: {
    type: String,
    default: 'USD',
    enum: ['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'CNY', 'KRW']
  },
  category: {
    type: String,
    enum: [
      'food', 'transport', 'transportation', 'accommodation', 'entertainment', 
      'shopping', 'utilities', 'healthcare', 'education', 'other'
    ],
    default: 'other'
  },
  date: {
    type: Date,
    default: Date.now
  },
  
  // Who paid for the expense (can be multiple payers)
  paidBy: [{
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    },
    amount: {
      type: Number,
      required: true,
      min: 0
    }
  }],
  
  // Group this expense belongs to
  group: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Group',
    required: true
  },
  
  // How the expense is split
  splitMethod: {
    type: String,
    enum: [
      'equal',           // Split Equally (Default)
      'unequal',         // Split by Exact Amounts  
      'percentage',      // Split by Percentages
      'shares',          // Split by Shares (Ratios)
      'adjustment',      // Split by Adjustment (Manual Settling)
      'multiple_payers'  // Multiple people paid, split among group
    ],
    default: 'equal'
  },
  
  // Split details for each participant
  splits: [{
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    },
    amount: {
      type: Number,
      required: true,
      min: 0
    },
    percentage: {
      type: Number,
      min: 0,
      max: 100,
      default: 0
    },
    shares: {
      type: Number,
      min: 0,
      default: 1
    },
    adjustment: {
      type: Number,
      default: 0
    },
    isIncluded: {
      type: Boolean,
      default: true
    },
    isExcluded: {
      type: Boolean,
      default: false
    },
    splitReason: {
      type: String,
      maxlength: [200, 'Split reason cannot exceed 200 characters']
    },
    isPaid: {
      type: Boolean,
      default: false
    },
    paidAt: Date,
    netAmount: {
      type: Number,
      default: 0  // What they owe (+) or are owed (-)
    }
  }],
  
  // Receipt/attachment info
  receipt: {
    url: String,
    filename: String,
    uploadedAt: Date
  },
  
  // Notes/comments
  notes: {
    type: String,
    maxlength: [500, 'Notes cannot exceed 500 characters']
  },
  
  // Status
  isActive: {
    type: Boolean,
    default: true
  },
  isSettled: {
    type: Boolean,
    default: false
  },
  settledAt: Date,
  
  // Audit fields
  createdBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  updatedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Indexes
expenseSchema.index({ group: 1, date: -1 });
expenseSchema.index({ 'paidBy.user': 1 });
expenseSchema.index({ 'splits.user': 1 });
expenseSchema.index({ createdAt: -1 });
expenseSchema.index({ category: 1 });
expenseSchema.index({ splitMethod: 1 });

// Virtual for total splits amount
expenseSchema.virtual('totalSplitAmount').get(function() {
  return this.splits.reduce((total, split) => total + split.amount, 0);
});

// Virtual for remaining amount
expenseSchema.virtual('remainingAmount').get(function() {
  const paidAmount = this.splits
    .filter(split => split.isPaid)
    .reduce((total, split) => total + split.amount, 0);
  return this.amount - paidAmount;
});

// Virtual for split count
expenseSchema.virtual('splitCount').get(function() {
  return this.splits.length;
});

// Virtual for total paid amount
expenseSchema.virtual('totalPaidAmount').get(function() {
  return this.paidBy.reduce((total, payer) => total + payer.amount, 0);
});

// Virtual for number of payers
expenseSchema.virtual('payerCount').get(function() {
  return this.paidBy.length;
});

// Pre-save middleware to validate splits
expenseSchema.pre('save', function(next) {
  // Ensure splits total equals expense amount (with small tolerance for rounding)
  const totalSplits = this.splits.reduce((total, split) => total + split.amount, 0);
  const tolerance = 0.01;
  
  if (Math.abs(totalSplits - this.amount) > tolerance) {
    return next(new Error('Split amounts must equal the total expense amount'));
  }
  
  // Ensure all split users are unique
  const userIds = this.splits.map(split => split.user.toString());
  const uniqueUserIds = [...new Set(userIds)];
  
  if (userIds.length !== uniqueUserIds.length) {
    return next(new Error('Each user can only have one split per expense'));
  }
  
  next();
});

// Method to calculate equal splits
expenseSchema.methods.calculateEqualSplits = function(userIds) {
  const splitAmount = this.amount / userIds.length;
  
  this.splits = userIds.map(userId => ({
    user: userId,
    amount: splitAmount,
    percentage: 100 / userIds.length,
    shares: 1,
    isIncluded: true,
    isExcluded: false,
    adjustment: 0,
    netAmount: splitAmount
  }));
  
  this.splitMethod = 'equal';
  return this;
};

// Method to calculate percentage splits
expenseSchema.methods.calculatePercentageSplits = function(userPercentages) {
  // userPercentages: [{ userId, percentage }]
  const totalPercentage = userPercentages.reduce((total, up) => total + up.percentage, 0);
  
  if (Math.abs(totalPercentage - 100) > 0.01) {
    throw new Error('Percentages must total 100%');
  }
  
  this.splits = userPercentages.map(up => ({
    user: up.userId,
    amount: (this.amount * up.percentage) / 100,
    percentage: up.percentage,
    shares: up.percentage
  }));
  
  return this;
};

// Method to calculate amount splits
expenseSchema.methods.calculateAmountSplits = function(userAmounts) {
  // userAmounts: [{ userId, amount }]
  const totalAmount = userAmounts.reduce((total, ua) => total + ua.amount, 0);
  
  if (Math.abs(totalAmount - this.amount) > 0.01) {
    throw new Error('Split amounts must equal the total expense amount');
  }
  
  this.splits = userAmounts.map(ua => ({
    user: ua.userId,
    amount: ua.amount,
    percentage: (ua.amount / this.amount) * 100,
    shares: ua.amount
  }));
  
  return this;
};

// Method to calculate share splits
expenseSchema.methods.calculateShareSplits = function(userShares) {
  // userShares: [{ userId, shares }]
  const totalShares = userShares.reduce((total, us) => total + us.shares, 0);
  
  this.splits = userShares.map(us => ({
    user: us.userId,
    amount: (this.amount * us.shares) / totalShares,
    percentage: (us.shares / totalShares) * 100,
    shares: us.shares
  }));
  
  return this;
};

// Method to mark split as paid
expenseSchema.methods.markSplitPaid = function(userId) {
  const split = this.splits.find(s => s.user.toString() === userId.toString());
  if (split) {
    split.isPaid = true;
    split.paidAt = new Date();
  }
  return this;
};

// Method to check if expense is fully settled
expenseSchema.methods.checkIfSettled = function() {
  const allPaid = this.splits.every(split => split.isPaid);
  if (allPaid && !this.isSettled) {
    this.isSettled = true;
    this.settledAt = new Date();
  }
  return this;
};

// Method to calculate splits by shares
expenseSchema.methods.calculateShareSplits = function(userShares) {
  const totalShares = Object.values(userShares).reduce((sum, shares) => sum + shares, 0);
  if (totalShares === 0) throw new Error('Total shares must be greater than 0');
  
  const amountPerShare = this.amount / totalShares;
  
  this.splits = Object.entries(userShares).map(([userId, shares]) => {
    const amount = amountPerShare * shares;
    return {
      user: userId,
      amount: amount,
      percentage: (amount / this.amount) * 100,
      shares: shares,
      isIncluded: true,
      isExcluded: false,
      adjustment: 0,
      netAmount: amount
    };
  });
  
  this.splitMethod = 'shares';
  return this;
};

// Method to calculate splits with multiple payers
expenseSchema.methods.calculateMultiplePayerSplits = function(payers, participants) {
  const totalPaid = payers.reduce((sum, payer) => sum + payer.amount, 0);
  if (Math.abs(totalPaid - this.amount) > 0.01) {
    throw new Error('Total paid amount must equal expense amount');
  }
  
  // Set paidBy array
  this.paidBy = payers.map(payer => ({
    user: payer.user,
    amount: payer.amount
  }));
  
  // Calculate equal split among participants
  const splitAmount = this.amount / participants.length;
  
  this.splits = participants.map(userId => {
    const paidAmount = payers.find(p => p.user.toString() === userId.toString())?.amount || 0;
    const netAmount = splitAmount - paidAmount;
    
    return {
      user: userId,
      amount: splitAmount,
      percentage: 100 / participants.length,
      shares: 1,
      isIncluded: true,
      isExcluded: false,
      adjustment: 0,
      netAmount: netAmount,
      splitReason: netAmount > 0 
        ? `Owes ${netAmount.toFixed(2)}`
        : netAmount < 0 
          ? `Owed ${Math.abs(netAmount).toFixed(2)}`
          : 'Settled'
    };
  });
  
  this.splitMethod = 'multiple_payers';
  return this;
};

// Method to calculate unequal splits
expenseSchema.methods.calculateUnequalSplits = function(userAmounts) {
  const totalAmount = Object.values(userAmounts).reduce((sum, amount) => sum + amount, 0);
  if (Math.abs(totalAmount - this.amount) > 0.01) {
    throw new Error('Split amounts must equal expense amount');
  }
  
  this.splits = Object.entries(userAmounts).map(([userId, amount]) => ({
    user: userId,
    amount: amount,
    percentage: (amount / this.amount) * 100,
    shares: 1,
    isIncluded: true,
    isExcluded: false,
    adjustment: 0,
    netAmount: amount
  }));
  
  this.splitMethod = 'unequal';
  return this;
};

// Method to apply adjustments to existing splits
expenseSchema.methods.applyAdjustments = function(adjustments) {
  this.splits.forEach(split => {
    const adjustment = adjustments[split.user.toString()] || 0;
    split.adjustment = adjustment;
    split.amount += adjustment;
    split.percentage = (split.amount / this.amount) * 100;
    split.netAmount = split.amount;
  });
  
  this.splitMethod = 'adjustment';
  return this;
};

// Static method to get expenses by group
expenseSchema.statics.findByGroup = function(groupId, options = {}) {
  const query = this.find({ group: groupId, isActive: true });
  
  if (options.category) {
    query.where({ category: options.category });
  }
  
  if (options.dateFrom) {
    query.where({ date: { $gte: options.dateFrom } });
  }
  
  if (options.dateTo) {
    query.where({ date: { $lte: options.dateTo } });
  }
  
  return query
    .populate('paidBy.user', 'name email avatar')
    .populate('splits.user', 'name email avatar')
    .populate('createdBy', 'name email')
    .sort({ date: -1 });
};

// Static method to get user's expenses
expenseSchema.statics.findByUser = function(userId) {
  return this.find({
    $or: [
      { 'paidBy.user': userId },
      { 'splits.user': userId }
    ],
    isActive: true
  })
  .populate('paidBy.user', 'name email avatar')
  .populate('group', 'name avatar')
  .populate('splits.user', 'name email avatar')
  .sort({ date: -1 });
};

module.exports = mongoose.model('Expense', expenseSchema);
