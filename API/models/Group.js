const mongoose = require('mongoose');

const groupSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Group name is required'],
    trim: true,
    maxlength: [50, 'Group name cannot exceed 50 characters']
  },
  description: {
    type: String,
    trim: true,
    maxlength: [200, 'Description cannot exceed 200 characters']
  },
  avatar: {
    type: String, // URL to group image
    default: null
  },
  currency: {
    type: String,
    default: 'USD',
    enum: ['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY']
  },
  category: {
    type: String,
    enum: ['trip', 'home', 'couple', 'friends', 'work', 'other'],
    default: 'other'
  },
  members: [{
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    },
    role: {
      type: String,
      enum: ['admin', 'member'],
      default: 'member'
    },
    joinedAt: {
      type: Date,
      default: Date.now
    },
    isActive: {
      type: Boolean,
      default: true
    }
  }],
  expenses: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Expense'
  }],
  totalExpenses: {
    type: Number,
    default: 0
  },
  isActive: {
    type: Boolean,
    default: true
  },
  settings: {
    allowMemberInvites: {
      type: Boolean,
      default: true
    },
    requireApprovalForExpenses: {
      type: Boolean,
      default: false
    },
    defaultSplitMethod: {
      type: String,
      enum: ['equal', 'percentage', 'amount', 'shares'],
      default: 'equal'
    }
  },
  inviteCode: {
    type: String,
    unique: true,
    sparse: true
  },
  createdBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Indexes
groupSchema.index({ createdBy: 1 });
groupSchema.index({ 'members.user': 1 });
groupSchema.index({ inviteCode: 1 });
groupSchema.index({ createdAt: -1 });

// Virtual for member count
groupSchema.virtual('memberCount').get(function() {
  return this.members ? this.members.filter(m => m.isActive).length : 0;
});

// Virtual for expense count
groupSchema.virtual('expenseCount').get(function() {
  return this.expenses ? this.expenses.length : 0;
});

// Pre-save middleware to generate invite code
groupSchema.pre('save', function(next) {
  if (this.isNew && !this.inviteCode) {
    this.inviteCode = Math.random().toString(36).substring(2, 8).toUpperCase();
  }
  next();
});

// Method to check if user is admin
groupSchema.methods.isAdmin = function(userId) {
  const member = this.members.find(m => {
    // Handle both populated and non-populated user references
    const memberUserId = m.user._id ? m.user._id.toString() : m.user.toString();
    return memberUserId === userId.toString() && m.isActive;
  });
  return member && member.role === 'admin';
};

// Method to check if user is member
groupSchema.methods.isMember = function(userId) {
  const member = this.members.find(m => {
    // Handle both populated and non-populated user references
    const memberUserId = m.user._id ? m.user._id.toString() : m.user.toString();
    return memberUserId === userId.toString() && m.isActive;
  });
  return !!member;
};

// Method to add member
groupSchema.methods.addMember = function(userId, role = 'member') {
  // Check if user is already a member
  const existingMember = this.members.find(m => 
    m.user.toString() === userId.toString()
  );
  
  if (existingMember) {
    if (!existingMember.isActive) {
      existingMember.isActive = true;
      existingMember.joinedAt = new Date();
    }
    return this;
  }
  
  this.members.push({
    user: userId,
    role: role,
    joinedAt: new Date(),
    isActive: true
  });
  
  return this;
};

// Method to remove member
groupSchema.methods.removeMember = function(userId) {
  const memberIndex = this.members.findIndex(m => 
    m.user.toString() === userId.toString()
  );
  
  if (memberIndex > -1) {
    this.members[memberIndex].isActive = false;
  }
  
  return this;
};

// Static method to find groups by user
groupSchema.statics.findByUser = function(userId) {
  return this.find({
    'members.user': userId,
    'members.isActive': true,
    isActive: true
  }).populate('members.user', 'name email avatar')
    .populate('createdBy', 'name email avatar')
    .sort({ updatedAt: -1 });
};

module.exports = mongoose.model('Group', groupSchema);
