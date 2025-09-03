const express = require('express');
const {
  getGroups,
  getGroup,
  createGroup,
  updateGroup,
  deleteGroup,
  addMember,
  removeMember,
  updateMemberRole,
  getGroupExpenses,
  getGroupBalances,
  joinGroupByInvite
} = require('../controllers/groupController');

const { protect } = require('../middleware/auth');
const { generalLimiter } = require('../middleware/rateLimiter');
const {
  validateCreateGroup,
  validateUpdateGroup,
  validateAddMember,
  handleValidationErrors
} = require('../middleware/validation');

const router = express.Router();

// Apply protection to all routes
router.use(protect);

// Group routes
router
  .route('/')
  .get(generalLimiter, getGroups)
  .post(generalLimiter, validateCreateGroup, handleValidationErrors, createGroup);

router
  .route('/:id')
  .get(generalLimiter, getGroup)
  .put(generalLimiter, validateUpdateGroup, handleValidationErrors, updateGroup)
  .delete(generalLimiter, deleteGroup);

// Member management
router
  .route('/:id/members')
  .post(generalLimiter, validateAddMember, handleValidationErrors, addMember);

router
  .route('/:id/members/:userId')
  .put(generalLimiter, updateMemberRole)
  .delete(generalLimiter, removeMember);

// Group expenses and balances
router.get('/:id/expenses', generalLimiter, getGroupExpenses);
router.get('/:id/balances', generalLimiter, getGroupBalances);

// Join by invite code
router.post('/join/:inviteCode', generalLimiter, joinGroupByInvite);

module.exports = router;
