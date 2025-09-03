const express = require('express');
const {
  updateProfile,
  updateSettings,
  uploadAvatar,
  deleteAccount,
  getUserById,
  searchUsers,
  getAllUsers,
  sendFriendRequest,
  respondToFriendRequest,
  getFriendRequests,
  removeFriend,
  getFriends
} = require('../controllers/userController');

const { protect } = require('../middleware/auth');
const { generalLimiter } = require('../middleware/rateLimiter');
const {
  validateUpdateProfile,
  handleValidationErrors
} = require('../middleware/validation');

const router = express.Router();

// Apply protection to all routes
router.use(protect);
router.use(generalLimiter);

// Profile routes
router.put('/profile', validateUpdateProfile, handleValidationErrors, updateProfile);
router.put('/settings', updateSettings);
router.put('/avatar', uploadAvatar);
router.delete('/account', deleteAccount);

// User discovery
router.get('/search', searchUsers);
router.get('/all', getAllUsers);
router.get('/:id', getUserById);

// Friends management
router.get('/friends', getFriends);
router.get('/friend-requests', getFriendRequests);
router.post('/friend-request/:userId', sendFriendRequest);
router.put('/friend-request/:requestId', respondToFriendRequest);
router.delete('/friends/:friendId', removeFriend);

module.exports = router;
