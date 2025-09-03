const express = require('express');
const {
  register,
  login,
  logout,
  getMe,
  verifyEmail,
  resendVerification,
  forgotPassword,
  resetPassword,
  updatePassword,
  forgotPasswordOTP,
  resetPasswordOTP
} = require('../controllers/authController');

const { protect } = require('../middleware/auth');
const { authLimiter, passwordResetLimiter } = require('../middleware/rateLimiter');
const {
  validateRegister,
  validateLogin,
  validateForgotPassword,
  validateResetPassword,
  validateChangePassword,
  validateOTPPasswordReset,
  handleValidationErrors
} = require('../middleware/validation');

const router = express.Router();

// Public routes
router.post('/register', authLimiter, validateRegister, handleValidationErrors, register);
router.post('/login', authLimiter, validateLogin, handleValidationErrors, login);
router.get('/verify-email/:token', verifyEmail);
router.post('/resend-verification', authLimiter, resendVerification);
router.post('/forgot-password', passwordResetLimiter, validateForgotPassword, handleValidationErrors, forgotPassword);
router.put('/reset-password/:resettoken', passwordResetLimiter, validateResetPassword, handleValidationErrors, resetPassword);
router.post('/forgot-password-otp', passwordResetLimiter, validateForgotPassword, handleValidationErrors, forgotPasswordOTP);
router.post('/reset-password-otp', passwordResetLimiter, validateOTPPasswordReset, handleValidationErrors, resetPasswordOTP);

// Protected routes
router.post('/logout', protect, logout);
router.get('/me', protect, getMe);
router.put('/update-password', protect, validateChangePassword, handleValidationErrors, updatePassword);

module.exports = router;
