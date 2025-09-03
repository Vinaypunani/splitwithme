const User = require('../models/User');

// @desc    Update user profile
// @route   PUT /api/users/profile
// @access  Private
exports.updateProfile = async (req, res, next) => {
  try {
    const fieldsToUpdate = {
      name: req.body.name,
      phone: req.body.phone,
      bio: req.body.bio,
      dateOfBirth: req.body.dateOfBirth,
      currency: req.body.currency,
      defaultSplitMethod: req.body.defaultSplitMethod
    };

    // Remove undefined fields
    Object.keys(fieldsToUpdate).forEach(key => 
      fieldsToUpdate[key] === undefined && delete fieldsToUpdate[key]
    );

    const user = await User.findByIdAndUpdate(
      req.user.id,
      fieldsToUpdate,
      {
        new: true,
        runValidators: true
      }
    );

    res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      data: user
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update user settings
// @route   PUT /api/users/settings
// @access  Private
exports.updateSettings = async (req, res, next) => {
  try {
    const { notifications, settings } = req.body;

    const updateFields = {};
    
    if (notifications) {
      updateFields.notifications = notifications;
    }
    
    if (settings) {
      updateFields.settings = settings;
    }

    const user = await User.findByIdAndUpdate(
      req.user.id,
      updateFields,
      {
        new: true,
        runValidators: true
      }
    );

    res.status(200).json({
      success: true,
      message: 'Settings updated successfully',
      data: user
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Upload user avatar
// @route   PUT /api/users/avatar
// @access  Private
exports.uploadAvatar = async (req, res, next) => {
  try {
    // This would typically handle file upload
    // For now, we'll just accept a URL
    const { avatar } = req.body;

    const user = await User.findByIdAndUpdate(
      req.user.id,
      { avatar },
      {
        new: true,
        runValidators: true
      }
    );

    res.status(200).json({
      success: true,
      message: 'Avatar updated successfully',
      data: user
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Delete user account
// @route   DELETE /api/users/account
// @access  Private
exports.deleteAccount = async (req, res, next) => {
  try {
    // Soft delete - deactivate account
    await User.findByIdAndUpdate(req.user.id, {
      isActive: false,
      email: `deleted_${Date.now()}_${req.user.email}` // Prevent email conflicts
    });

    res.status(200).json({
      success: true,
      message: 'Account deactivated successfully'
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get user by ID
// @route   GET /api/users/:id
// @access  Private
exports.getUserById = async (req, res, next) => {
  try {
    const user = await User.findById(req.params.id)
      .select('-password -refreshTokens -resetPasswordToken -emailVerificationToken');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    res.status(200).json({
      success: true,
      data: user
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Search users by email or name
// @route   GET /api/users/search
// @access  Private
exports.searchUsers = async (req, res, next) => {
  try {
    const { q } = req.query;

    if (!q || q.length < 2) {
      return res.status(400).json({
        success: false,
        message: 'Search query must be at least 2 characters long'
      });
    }

    const users = await User.find({
      $and: [
        { _id: { $ne: req.user.id } }, // Exclude current user
        { isActive: true },
        { isEmailVerified: true },
        {
          $or: [
            { name: { $regex: q, $options: 'i' } },
            { email: { $regex: q, $options: 'i' } }
          ]
        }
      ]
    })
    .select('name email avatar')
    .limit(10);

    res.status(200).json({
      success: true,
      data: users
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get all users (for member selection)
// @route   GET /api/users/all
// @access  Private
exports.getAllUsers = async (req, res, next) => {
  try {
    const { limit = 50 } = req.query;
    
    const users = await User.find({
      _id: { $ne: req.user.id }, // Exclude current user
      isActive: true,
      isEmailVerified: true
    })
    .select('name email avatar createdAt')
    .limit(parseInt(limit))
    .sort({ name: 1 });

    res.status(200).json({
      success: true,
      count: users.length,
      data: users
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Send friend request
// @route   POST /api/users/friend-request/:userId
// @access  Private
exports.sendFriendRequest = async (req, res, next) => {
  try {
    const { userId } = req.params;

    if (userId === req.user.id.toString()) {
      return res.status(400).json({
        success: false,
        message: 'Cannot send friend request to yourself'
      });
    }

    const targetUser = await User.findById(userId);
    if (!targetUser) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Check if already friends
    if (req.user.friends.includes(userId)) {
      return res.status(400).json({
        success: false,
        message: 'Already friends with this user'
      });
    }

    // Check if request already exists
    const existingRequest = targetUser.friendRequests.find(
      request => request.from.toString() === req.user.id.toString()
    );

    if (existingRequest) {
      return res.status(400).json({
        success: false,
        message: 'Friend request already sent'
      });
    }

    // Add friend request
    targetUser.friendRequests.push({
      from: req.user.id,
      status: 'pending'
    });

    await targetUser.save();

    res.status(200).json({
      success: true,
      message: 'Friend request sent successfully'
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Respond to friend request
// @route   PUT /api/users/friend-request/:requestId
// @access  Private
exports.respondToFriendRequest = async (req, res, next) => {
  try {
    const { requestId } = req.params;
    const { status } = req.body; // 'accepted' or 'rejected'

    if (!['accepted', 'rejected'].includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Status must be either accepted or rejected'
      });
    }

    const user = await User.findById(req.user.id);
    const requestIndex = user.friendRequests.findIndex(
      request => request._id.toString() === requestId
    );

    if (requestIndex === -1) {
      return res.status(404).json({
        success: false,
        message: 'Friend request not found'
      });
    }

    const request = user.friendRequests[requestIndex];

    if (status === 'accepted') {
      // Add each other as friends
      const requester = await User.findById(request.from);
      
      user.friends.push(request.from);
      requester.friends.push(user._id);

      await Promise.all([user.save(), requester.save()]);
    }

    // Remove the friend request
    user.friendRequests.splice(requestIndex, 1);
    await user.save();

    res.status(200).json({
      success: true,
      message: `Friend request ${status} successfully`
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get friend requests
// @route   GET /api/users/friend-requests
// @access  Private
exports.getFriendRequests = async (req, res, next) => {
  try {
    const user = await User.findById(req.user.id)
      .populate('friendRequests.from', 'name email avatar');

    const pendingRequests = user.friendRequests.filter(
      request => request.status === 'pending'
    );

    res.status(200).json({
      success: true,
      data: pendingRequests
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Remove friend
// @route   DELETE /api/users/friends/:friendId
// @access  Private
exports.removeFriend = async (req, res, next) => {
  try {
    const { friendId } = req.params;

    const [user, friend] = await Promise.all([
      User.findById(req.user.id),
      User.findById(friendId)
    ]);

    if (!friend) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Remove from both users' friend lists
    user.friends.pull(friendId);
    friend.friends.pull(req.user.id);

    await Promise.all([user.save(), friend.save()]);

    res.status(200).json({
      success: true,
      message: 'Friend removed successfully'
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get user's friends
// @route   GET /api/users/friends
// @access  Private
exports.getFriends = async (req, res, next) => {
  try {
    const user = await User.findById(req.user.id)
      .populate('friends', 'name email avatar totalOwed totalOwing netBalance');

    res.status(200).json({
      success: true,
      data: user.friends
    });
  } catch (error) {
    next(error);
  }
};
