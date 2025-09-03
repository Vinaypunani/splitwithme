const axios = require('axios');
require('dotenv').config();

const BASE_URL = 'http://localhost:3000/api';

// Test group access
async function testGroupAccess() {
  try {
    console.log('🔐 Testing Group Access...\n');
    
    // First, login with the user who created the group
    console.log('1️⃣ Logging in as vinay Punani...');
    const loginResponse = await axios.post(`${BASE_URL}/auth/login`, {
      email: 'vinaypunani@gmail.com',
      password: 'yourpassword' // You'll need to use the correct password
    });
    
    if (!loginResponse.data.success) {
      console.error('❌ Login failed:', loginResponse.data.message);
      console.log('💡 Make sure you use the correct password for vinaypunani@gmail.com');
      return;
    }
    
    const token = loginResponse.data.data.token;
    const user = loginResponse.data.data.user;
    console.log('✅ Login successful!');
    console.log(`   User: ${user.name} (${user.email})`);
    console.log(`   User ID: ${user._id}`);
    console.log(`   Token: ${token.substring(0, 20)}...`);
    
    // Now try to access the specific group
    console.log('\n2️⃣ Accessing group 68b8a55b7a9720ad10cbf03f...');
    const groupId = '68b8a55b7a9720ad10cbf03f';
    
    try {
      const groupResponse = await axios.get(`${BASE_URL}/groups/${groupId}`, {
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        }
      });
      
      console.log('✅ Group access successful!');
      console.log('   Group:', groupResponse.data.data.name);
      console.log('   Members:', groupResponse.data.data.members.length);
      
    } catch (groupError) {
      console.error('❌ Group access failed!');
      console.error('   Status:', groupError.response?.status);
      console.error('   Message:', groupError.response?.data?.message);
      console.error('   Full Error:', groupError.response?.data);
      
      // Check server logs for debugging info
      console.log('\n💡 Check the server console for detailed debugging logs');
      console.log('   The server should show:');
      console.log('   - 🔐 AUTHENTICATED USER info');
      console.log('   - 🔍 MEMBERSHIP DEBUG details');
    }
    
  } catch (error) {
    console.error('❌ Test failed:', error.response?.data || error.message);
  }
}

// Also test with a simple token verification
async function testTokenVerification() {
  try {
    console.log('\n3️⃣ Testing token verification...');
    
    // Try to get user profile to verify token works
    const loginResponse = await axios.post(`${BASE_URL}/auth/login`, {
      email: 'vinaypunani@gmail.com',
      password: 'yourpassword' // You'll need to use the correct password
    });
    
    if (loginResponse.data.success) {
      const token = loginResponse.data.data.token;
      
      const profileResponse = await axios.get(`${BASE_URL}/users/profile`, {
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });
      
      console.log('✅ Token verification successful!');
      console.log('   Profile:', profileResponse.data.data.name);
      console.log('   ID:', profileResponse.data.data._id);
    }
    
  } catch (error) {
    console.error('❌ Token verification failed:', error.response?.data || error.message);
  }
}

console.log('🧪 GROUP ACCESS TEST');
console.log('===================');
console.log('This will test the exact API calls your Flutter app is making.');
console.log('Make sure the backend server is running on localhost:3000\n');

testGroupAccess().then(() => {
  testTokenVerification();
});
