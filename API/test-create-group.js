const axios = require('axios');

const BASE_URL = 'http://localhost:3000/api';

// Test user credentials (you'll need to use actual credentials)
const testUser = {
  email: 'test@example.com',
  password: 'password123'
};

async function testCreateGroup() {
  try {
    console.log('🔐 Logging in...');
    
    // First login to get token
    const loginResponse = await axios.post(`${BASE_URL}/auth/login`, testUser);
    
    if (!loginResponse.data.success) {
      console.error('❌ Login failed:', loginResponse.data.message);
      return;
    }
    
    const token = loginResponse.data.data.token;
    console.log('✅ Login successful');
    
    // Create a test group
    console.log('📝 Creating test group...');
    const groupData = {
      name: 'Test Group',
      description: 'A test group for debugging',
      currency: 'USD',
      category: 'friends'
    };
    
    const createResponse = await axios.post(`${BASE_URL}/groups`, groupData, {
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json'
      }
    });
    
    if (createResponse.data.success) {
      console.log('✅ Group created successfully:', createResponse.data.data);
      
      // Get all groups to verify
      console.log('📋 Fetching all groups...');
      const groupsResponse = await axios.get(`${BASE_URL}/groups`, {
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });
      
      console.log('✅ Groups fetched:', groupsResponse.data.data);
      
    } else {
      console.error('❌ Group creation failed:', createResponse.data.message);
    }
    
  } catch (error) {
    console.error('❌ Error:', error.response?.data || error.message);
  }
}

testCreateGroup();
