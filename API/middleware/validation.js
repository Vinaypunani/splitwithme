const { body, validationResult } = require('express-validator');

// Handle validation errors
exports.handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  
  if (!errors.isEmpty()) {
    const errorMessages = errors.array().map(error => ({
      field: error.path,
      message: error.msg,
      value: error.value
    }));

    console.log('❌ Validation Errors:', JSON.stringify(errorMessages, null, 2));
    console.log('📝 Request Body:', JSON.stringify(req.body, null, 2));

    return res.status(400).json({
      success: false,
      message: 'Validation failed',
      errors: errorMessages
    });
  }
  
  next();
};

// Validation rules for user registration
exports.validateRegister = [
  body('name')
    .trim()
    .isLength({ min: 2, max: 50 })
    .withMessage('Name must be between 2 and 50 characters'),
  
  body('email')
    .isEmail()
    .normalizeEmail()
    .withMessage('Please provide a valid email address'),
  
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters long'),
  
  body('phone')
    .optional()
    .matches(/^\+?[\d\s-()]+$/)
    .withMessage('Please provide a valid phone number')
];

// Validation rules for user login
exports.validateLogin = [
  body('email')
    .isEmail()
    .normalizeEmail()
    .withMessage('Please provide a valid email address'),
  
  body('password')
    .notEmpty()
    .withMessage('Password is required')
];

// Validation rules for forgot password
exports.validateForgotPassword = [
  body('email')
    .isEmail()
    .normalizeEmail()
    .withMessage('Please provide a valid email address')
];

// Validation rules for reset password
exports.validateResetPassword = [
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters long')
    .matches(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/)
    .withMessage('Password must contain at least one lowercase letter, one uppercase letter, and one number'),
  
  body('confirmPassword')
    .custom((value, { req }) => {
      if (value !== req.body.password) {
        throw new Error('Passwords do not match');
      }
      return true;
    })
];

// Validation rules for updating profile
exports.validateUpdateProfile = [
  body('name')
    .optional()
    .trim()
    .isLength({ min: 2, max: 50 })
    .withMessage('Name must be between 2 and 50 characters')
    .matches(/^[a-zA-Z\s]+$/)
    .withMessage('Name can only contain letters and spaces'),
  
  body('phone')
    .optional()
    .matches(/^\+?[\d\s-()]+$/)
    .withMessage('Please provide a valid phone number'),
  
  body('bio')
    .optional()
    .isLength({ max: 200 })
    .withMessage('Bio cannot be more than 200 characters'),
  
  body('currency')
    .optional()
    .isIn(['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'CNY', 'KRW'])
    .withMessage('Invalid currency'),
  
  body('defaultSplitMethod')
    .optional()
    .isIn(['equal', 'percentage', 'exact'])
    .withMessage('Invalid split method')
];

// Validation rules for changing password
exports.validateChangePassword = [
  body('currentPassword')
    .notEmpty()
    .withMessage('Current password is required'),
  
  body('newPassword')
    .isLength({ min: 6 })
    .withMessage('New password must be at least 6 characters long'),
  
  body('confirmPassword')
    .custom((value, { req }) => {
      if (value !== req.body.newPassword) {
        throw new Error('Passwords do not match');
      }
      return true;
    })
];

// Validate OTP password reset
exports.validateOTPPasswordReset = [
  body('email')
    .isEmail()
    .normalizeEmail()
    .withMessage('Please provide a valid email address'),
  
  body('otp')
    .isLength({ min: 6, max: 6 })
    .isNumeric()
    .withMessage('OTP must be a 6-digit number'),
  
  body('newPassword')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters long')
];

// Validate group creation
exports.validateCreateGroup = [
  body('name')
    .trim()
    .isLength({ min: 2, max: 50 })
    .withMessage('Group name must be between 2 and 50 characters'),
  
  body('description')
    .optional()
    .trim()
    .isLength({ max: 200 })
    .withMessage('Description cannot exceed 200 characters'),
  
  body('currency')
    .optional()
    .isIn(['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'CNY', 'KRW'])
    .withMessage('Invalid currency'),
  
  body('category')
    .optional()
    .isIn(['trip', 'home', 'couple', 'friends', 'work', 'other'])
    .withMessage('Invalid category'),
  
  body('members')
    .optional()
    .isArray()
    .withMessage('Members must be an array'),
  
  body('members.*')
    .optional()
    .isMongoId()
    .withMessage('Invalid member ID')
];

// Validate group update
exports.validateUpdateGroup = [
  body('name')
    .optional()
    .trim()
    .isLength({ min: 2, max: 50 })
    .withMessage('Group name must be between 2 and 50 characters'),
  
  body('description')
    .optional()
    .trim()
    .isLength({ max: 200 })
    .withMessage('Description cannot exceed 200 characters'),
  
  body('currency')
    .optional()
    .isIn(['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'CNY', 'KRW'])
    .withMessage('Invalid currency'),
  
  body('category')
    .optional()
    .isIn(['trip', 'home', 'couple', 'friends', 'work', 'other'])
    .withMessage('Invalid category')
];

// Validate add member
exports.validateAddMember = [
  body('userId')
    .isMongoId()
    .withMessage('Invalid user ID'),
  
  body('role')
    .optional()
    .isIn(['admin', 'member'])
    .withMessage('Role must be admin or member')
];

// Validate expense creation
exports.validateCreateExpense = [
  body('description')
    .trim()
    .isLength({ min: 1, max: 100 })
    .withMessage('Description must be between 1 and 100 characters'),
  
  body('amount')
    .isFloat({ min: 0.01 })
    .withMessage('Amount must be greater than 0'),
  
  body('currency')
    .optional()
    .isIn(['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'CNY', 'KRW'])
    .withMessage('Invalid currency'),
  
  body('category')
    .optional()
    .isIn([
      'food', 'transport', 'transportation', 'accommodation', 'entertainment',
      'shopping', 'utilities', 'healthcare', 'education', 'other'
    ])
    .withMessage('Invalid category'),
  
  body('group')
    .isMongoId()
    .withMessage('Invalid group ID'),
  
  body('paidBy')
    .custom((value) => {
      // Handle both single user ID (legacy) and array of payers (new)
      if (typeof value === 'string') {
        // Legacy single payer
        return true;
      }
      if (Array.isArray(value)) {
        // New multiple payers format
        return value.length > 0 && value.every(payer => 
          payer.user && payer.amount && typeof payer.amount === 'number' && payer.amount > 0
        );
      }
      return false;
    })
    .withMessage('Invalid paidBy format'),
  
  body('splitMethod')
    .optional()
    .isIn(['equal', 'unequal', 'percentage', 'shares', 'adjustment', 'multiple_payers'])
    .withMessage('Invalid split method'),
  
  body('splits')
    .isArray({ min: 1 })
    .withMessage('Splits must be a non-empty array'),
  
  body('splits.*.user')
    .isMongoId()
    .withMessage('Invalid user ID in splits'),
  
  body('splits.*.amount')
    .isFloat({ min: 0 })
    .withMessage('Split amount must be a positive number'),
  
  body('splits.*.percentage')
    .optional()
    .isFloat({ min: 0, max: 100 })
    .withMessage('Split percentage must be between 0 and 100'),
  
  body('splits.*.shares')
    .optional()
    .isInt({ min: 0 })
    .withMessage('Split shares must be a non-negative integer'),
  
  body('splits.*.adjustment')
    .optional()
    .isFloat()
    .withMessage('Split adjustment must be a number'),
  
  body('splits.*.isIncluded')
    .optional()
    .isBoolean()
    .withMessage('isIncluded must be a boolean'),
  
  body('splits.*.isExcluded')
    .optional()
    .isBoolean()
    .withMessage('isExcluded must be a boolean'),
  
  body('notes')
    .optional()
    .trim()
    .isLength({ max: 500 })
    .withMessage('Notes cannot exceed 500 characters')
];

// Validate expense update
exports.validateUpdateExpense = [
  body('description')
    .optional()
    .trim()
    .isLength({ min: 1, max: 100 })
    .withMessage('Description must be between 1 and 100 characters'),
  
  body('amount')
    .optional()
    .isFloat({ min: 0.01 })
    .withMessage('Amount must be greater than 0'),
  
  body('category')
    .optional()
    .isIn([
      'food', 'transportation', 'accommodation', 'entertainment',
      'shopping', 'utilities', 'healthcare', 'education', 'other'
    ])
    .withMessage('Invalid category'),
  
  body('splitMethod')
    .optional()
    .isIn(['equal', 'unequal', 'percentage', 'amount', 'shares'])
    .withMessage('Invalid split method'),
  
  body('splits')
    .optional()
    .isArray({ min: 1 })
    .withMessage('Splits must be a non-empty array'),
  
  body('splits.*.user')
    .optional()
    .isMongoId()
    .withMessage('Invalid user ID in splits'),
  
  body('notes')
    .optional()
    .trim()
    .isLength({ max: 500 })
    .withMessage('Notes cannot exceed 500 characters')
];
