# 🚀 SplitWithMe Backend Setup Guide

This guide will help you set up and run the SplitWithMe backend API with your Flutter app.

## 📋 Prerequisites

Before you start, make sure you have:

- **Node.js** (v16 or higher) - [Download here](https://nodejs.org/)
- **MongoDB** - [Download here](https://www.mongodb.com/try/download/community) or use [MongoDB Atlas](https://www.mongodb.com/cloud/atlas) (cloud)
- **Git** (for cloning if needed)

## 🛠️ Backend Setup

### 1. Navigate to API Directory
```bash
cd API
```

### 2. Install Dependencies
```bash
npm install
```

### 3. Configure Environment Variables
```bash
# Copy the example environment file
cp config.env .env

# Edit the .env file with your settings
```

**Important Environment Variables to Update:**

```env
# MongoDB - Update this with your MongoDB connection string
MONGODB_URI=mongodb://localhost:27017/splitwithme

# JWT Secret - Change this to a secure random string
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production_make_it_very_long_and_random

# Email Settings (for password reset and verification)
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_app_password
```

### 4. Start MongoDB

**Option A: Local MongoDB**
```bash
# Windows
net start MongoDB

# macOS (if installed via Homebrew)
brew services start mongodb-community

# Linux
sudo systemctl start mongod
```

**Option B: MongoDB Atlas (Cloud)**
- Create a free cluster at [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
- Get your connection string and update `MONGODB_URI` in `.env`

### 5. Start the API Server
```bash
# Development mode (auto-restart on changes)
npm run dev

# Production mode
npm start
```

You should see:
```
🚀 SplitWithMe API Server running in development mode on port 3000
MongoDB Connected: localhost
```

## 📱 Flutter App Setup

### 1. Update Dependencies
The following dependencies have been added to `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.2.2
  flutter_secure_storage: ^9.2.2
```

### 2. Run Flutter App
```bash
# Get dependencies
flutter pub get

# Run the app
flutter run
```

## 🧪 Testing the Integration

### 1. Test API Health
Open your browser and go to:
```
http://localhost:3000/api/health
```

You should see:
```json
{
  "success": true,
  "message": "SplitWithMe API is running!",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "version": "1.0.0"
}
```

### 2. Test User Registration
In the Flutter app:
1. Complete onboarding
2. Go to Sign Up screen
3. Register with a valid email
4. Check your email for verification link

### 3. Test Login
After email verification:
1. Go to Sign In screen
2. Enter your credentials
3. You should be logged into the main app

## 🔧 API Endpoints Available

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `POST /api/auth/logout` - Logout user
- `GET /api/auth/me` - Get current user
- `POST /api/auth/forgot-password` - Request password reset
- `PUT /api/auth/update-password` - Change password

### User Management
- `PUT /api/users/profile` - Update profile
- `PUT /api/users/settings` - Update settings
- `GET /api/users/search` - Search users
- `POST /api/users/friend-request/:userId` - Send friend request
- `GET /api/users/friends` - Get friends list

## 🐛 Troubleshooting

### Common Issues

**1. MongoDB Connection Error**
```
Error: Database connection error: connect ECONNREFUSED 127.0.0.1:27017
```
**Solution:** Make sure MongoDB is running

**2. Flutter App Can't Connect to API**
```
Network error: Connection refused
```
**Solutions:**
- Make sure API server is running on port 3000
- For Android emulator: API uses `http://10.0.2.2:3000`
- For iOS simulator: API uses `http://localhost:3000`

**3. Email Verification Not Working**
**Solution:** Update email settings in `.env` file with valid SMTP credentials

**4. JWT Token Errors**
**Solution:** Make sure `JWT_SECRET` in `.env` is set to a secure random string

### Check API Status
Run the test script:
```bash
cd API
node test-api.js
```

## 📝 Next Steps

Now that your backend is set up, you can:

1. **Extend the API** - Add expense tracking, group management, etc.
2. **Add More Features** - Implement friend requests, notifications
3. **Deploy** - Deploy to production using services like Heroku, Railway, or DigitalOcean

## 🔒 Security Notes

- Change the default `JWT_SECRET` in production
- Use HTTPS in production
- Configure proper CORS settings
- Set up proper email service (not Gmail) for production
- Use environment variables for all sensitive data

## 📚 Documentation

- Full API documentation: `API/README.md`
- Postman collection: Available in API folder
- Database schema: See `API/models/User.js`

---

**Need Help?** Check the troubleshooting section or review the API logs for detailed error messages.
