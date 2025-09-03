const axios = require('axios');

const API_BASE = 'http://localhost:3000/api';

async function testAuth() {
  try {
    console.log('🧪 Testing Authentication Flow...\n');

    // Test 1: Health Check
    console.log('1. Testing API health...');
    const healthResponse = await axios.get(`${API_BASE}/health`);
    console.log('✅ API is healthy:', healthResponse.data);

    // Test 2: Register User
    console.log('\n2. Testing user registration...');
    const registerData = {
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123'
    };

    try {
      const registerResponse = await axios.post(`${API_BASE}/auth/register`, registerData);
      console.log('✅ Registration successful:', registerResponse.data);
    } catch (error) {
      if (error.response?.status === 400 && error.response.data.message.includes('already exists')) {
        console.log('ℹ️ User already exists, continuing with login test...');
      } else {
        throw error;
      }
    }

    // Test 3: Login User
    console.log('\n3. Testing user login...');
    const loginData = {
      email: 'test@example.com',
      password: 'password123'
    };

    const loginResponse = await axios.post(`${API_BASE}/auth/login`, loginData);
    console.log('✅ Login successful:', {
      success: loginResponse.data.success,
      message: loginResponse.data.message,
      hasToken: !!loginResponse.data.token,
      hasUser: !!loginResponse.data.user
    });

    const token = loginResponse.data.token;

    // Test 4: Get User Profile (with token)
    console.log('\n4. Testing get user profile...');
    const profileResponse = await axios.get(`${API_BASE}/auth/me`, {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    });
    console.log('✅ Profile fetch successful:', {
      success: profileResponse.data.success,
      userName: profileResponse.data.data?.name,
      userEmail: profileResponse.data.data?.email
    });

    // Test 5: Logout
    console.log('\n5. Testing logout...');
    const logoutResponse = await axios.post(`${API_BASE}/auth/logout`, {}, {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    });
    console.log('✅ Logout successful:', logoutResponse.data);

    console.log('\n🎉 All authentication tests passed!');

  } catch (error) {
    console.error('\n❌ Test failed:', {
      message: error.message,
      status: error.response?.status,
      data: error.response?.data
    });
  }
}

testAuth();
