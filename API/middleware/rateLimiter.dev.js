// Development rate limiter - No limits for development
// Use this file by renaming it to rateLimiter.js if you want to completely disable rate limiting

// No-op middleware that does nothing
const noLimit = (req, res, next) => {
  next();
};

// Export the same interface but with no-op functions
exports.generalLimiter = noLimit;
exports.authLimiter = noLimit;
exports.passwordResetLimiter = noLimit;
