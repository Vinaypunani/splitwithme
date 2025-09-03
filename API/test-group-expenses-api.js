const axios = require('axios');

const testGroupExpensesAPI = async () => {
  try {
    // Test without authentication first
    const response = await axios.get('http://localhost:3000/api/groups/68b8ace43075fe79533a2de5/expenses');
    console.log('✅ Response Status:', response.status);
    console.log('📄 Response Data:', JSON.stringify(response.data, null, 2));
  } catch (error) {
    console.log('❌ Error Status:', error.response?.status);
    console.log('📄 Error Response:', JSON.stringify(error.response?.data, null, 2));
    console.log('🔥 Full Error:', error.message);
  }
};

testGroupExpensesAPI();
