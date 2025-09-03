const express = require('express');
const {
  createExpense,
  getExpense,
  updateExpense,
  deleteExpense,
  markSplitPaid,
  getUserExpenses,
  getExpenseStats
} = require('../controllers/expenseController');

const { protect } = require('../middleware/auth');
const { generalLimiter } = require('../middleware/rateLimiter');
const {
  validateCreateExpense,
  validateUpdateExpense,
  handleValidationErrors
} = require('../middleware/validation');

const router = express.Router();

// Apply protection to all routes
router.use(protect);

// Expense routes
router
  .route('/')
  .post(generalLimiter, validateCreateExpense, handleValidationErrors, createExpense);

router
  .route('/:id')
  .get(generalLimiter, getExpense)
  .put(generalLimiter, validateUpdateExpense, handleValidationErrors, updateExpense)
  .delete(generalLimiter, deleteExpense);

// Split management
router.put('/:id/splits/:userId/pay', generalLimiter, markSplitPaid);

// User expenses
router.get('/user/expenses', generalLimiter, getUserExpenses);
router.get('/stats', generalLimiter, getExpenseStats);

module.exports = router;
