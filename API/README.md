# SplitWithMe API

A comprehensive backend API for the SplitWithMe expense splitting application built with Node.js, Express, and MongoDB.

## Features

### Authentication & Security
- ✅ User registration with email verification
- ✅ Secure login with JWT tokens
- ✅ Password reset functionality
- ✅ Account lockout after failed login attempts
- ✅ Rate limiting for API protection
- ✅ Password hashing with bcrypt
- ✅ Input validation and sanitization

### User Management
- ✅ User profiles with customizable settings
- ✅ Avatar upload support
- ✅ Friends system with friend requests
- ✅ User search functionality
- ✅ Account deactivation

### Split Cost Features (Ready for Extension)
- 📋 User model designed for expense tracking
- 📋 Currency preferences
- 📋 Default split methods
- 📋 Financial balance tracking
- 📋 Group membership support

## Tech Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT (JSON Web Tokens)
- **Security**: Helmet, CORS, Rate Limiting
- **Email**: Nodemailer
- **Validation**: Express Validator
- **Password Hashing**: bcryptjs

## Installation

1. **Clone the repository**
   ```bash
   cd API
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Setup environment variables**
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` with your configuration:
   ```env
   # Server Configuration
   PORT=3000
   NODE_ENV=development
   
   # MongoDB Configuration
   MONGODB_URI=mongodb://localhost:27017/splitwithme
   
   # JWT Configuration
   JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
   JWT_EXPIRE=7d
   JWT_REFRESH_EXPIRE=30d
   
   # Email Configuration (Gmail SMTP)
   EMAIL_HOST=smtp.gmail.com
   EMAIL_PORT=587
   EMAIL_USER=your_email@gmail.com
   EMAIL_PASS=your_app_password
   EMAIL_FROM=SplitWithMe <noreply@splitwithme.com>
   
   # Security
   BCRYPT_SALT_ROUNDS=12
   MAX_LOGIN_ATTEMPTS=5
   LOCKOUT_TIME=15
   
   # CORS
   FRONTEND_URL=http://localhost:3000
   ```

4. **Start MongoDB**
   Make sure MongoDB is running on your system.

5. **Run the application**
   ```bash
   # Development mode with auto-restart
   npm run dev
   
   # Production mode
   npm start
   ```

## API Endpoints

### Authentication Routes (`/api/auth`)

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| POST | `/register` | Register a new user | Public |
| POST | `/login` | Login user | Public |
| POST | `/logout` | Logout user | Private |
| GET | `/me` | Get current user | Private |
| GET | `/verify-email/:token` | Verify email address | Public |
| POST | `/resend-verification` | Resend verification email | Public |
| POST | `/forgot-password` | Request password reset | Public |
| PUT | `/reset-password/:token` | Reset password | Public |
| PUT | `/update-password` | Update password | Private |

### User Routes (`/api/users`)

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| PUT | `/profile` | Update user profile | Private |
| PUT | `/settings` | Update user settings | Private |
| PUT | `/avatar` | Upload user avatar | Private |
| DELETE | `/account` | Deactivate account | Private |
| GET | `/search` | Search users | Private |
| GET | `/:id` | Get user by ID | Private |
| GET | `/friends` | Get user's friends | Private |
| GET | `/friend-requests` | Get friend requests | Private |
| POST | `/friend-request/:userId` | Send friend request | Private |
| PUT | `/friend-request/:requestId` | Respond to friend request | Private |
| DELETE | `/friends/:friendId` | Remove friend | Private |

### Health Check (`/api/health`)

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| GET | `/health` | API health check | Public |

## Request/Response Examples

### Register User
```bash
POST /api/auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "SecurePass123",
  "phone": "+1234567890"
}
```

### Login User
```bash
POST /api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "SecurePass123"
}
```

### Update Profile
```bash
PUT /api/users/profile
Authorization: Bearer <your_jwt_token>
Content-Type: application/json

{
  "name": "John Smith",
  "bio": "Love splitting expenses with friends!",
  "currency": "USD",
  "defaultSplitMethod": "equal"
}
```

## Error Handling

The API uses consistent error responses:

```json
{
  "success": false,
  "message": "Error description",
  "errors": [
    {
      "field": "email",
      "message": "Email is required",
      "value": ""
    }
  ]
}
```

## Rate Limiting

- **General API**: 100 requests per 15 minutes
- **Authentication**: 10 requests per 15 minutes
- **Password Reset**: 3 requests per hour

## Security Features

1. **Password Security**
   - Minimum 6 characters
   - Must contain uppercase, lowercase, and number
   - Hashed with bcrypt (12 rounds)

2. **Account Protection**
   - Account lockout after 5 failed login attempts
   - 15-minute lockout period
   - Email verification required

3. **API Security**
   - Helmet for security headers
   - CORS configuration
   - Rate limiting
   - Input validation and sanitization

## Development

### Project Structure
```
API/
├── config/          # Database configuration
├── controllers/     # Route controllers
├── middleware/      # Custom middleware
├── models/         # Database models
├── routes/         # API routes
├── utils/          # Utility functions
├── server.js       # Main server file
└── package.json    # Dependencies and scripts
```

### Adding New Features

1. Create model in `models/`
2. Add controller in `controllers/`
3. Create routes in `routes/`
4. Add middleware if needed in `middleware/`
5. Update server.js to include new routes

## Contributing

1. Follow the existing code structure
2. Add proper validation for all inputs
3. Include error handling
4. Write clear commit messages
5. Test all endpoints before submitting

## License

MIT License - see LICENSE file for details.
