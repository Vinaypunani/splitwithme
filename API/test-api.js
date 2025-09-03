// Simple API test script
// Run with: node test-api.js

const API_BASE = 'http://localhost:3000/api';

async function testAPI() {
  console.log('🧪 Testing SplitWithMe API...\n');

  try {
    // Test 1: Health Check
    console.log('1️⃣ Testing Health Check...');
    const healthResponse = await fetch(`${API_BASE}/health`);
    const healthData = await healthResponse.json();
    
    if (healthData.success) {
      console.log('✅ Health Check: PASSED');
    } else {
      console.log('❌ Health Check: FAILED');
    }

    // Test 2: Register User
    console.log('\n2️⃣ Testing User Registration...');
    const registerData = {
      name: 'Test User',
      email: `test${Date.now()}@example.com`,
      password: 'TestPass123',
      phone: '+1234567890'
    };

    const registerResponse = await fetch(`${API_BASE}/auth/register`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(registerData)
    });

    const registerResult = await registerResponse.json();
    
    if (registerResult.success) {
      console.log('✅ User Registration: PASSED');
      console.log(`   Created user: ${registerResult.data.name} (${registerResult.data.email})`);
    } else {
      console.log('❌ User Registration: FAILED');
      console.log(`   Error: ${registerResult.message}`);
    }

    // Test 3: Login (will fail due to email not verified, but tests the endpoint)
    console.log('\n3️⃣ Testing User Login...');
    const loginResponse = await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        email: registerData.email,
        password: registerData.password
      })
    });

    const loginResult = await loginResponse.json();
    
    if (loginResult.success) {
      console.log('✅ User Login: PASSED');
    } else if (loginResult.needsEmailVerification) {
      console.log('⚠️ User Login: Email verification required (Expected)');
    } else {
      console.log('❌ User Login: FAILED');
      console.log(`   Error: ${loginResult.message}`);
    }

    console.log('\n🎉 API Test Complete!');
    console.log('\n📝 Notes:');
    console.log('   - Make sure MongoDB is running');
    console.log('   - Configure email settings in .env for full functionality');
    console.log('   - Email verification is required for login');

  } catch (error) {
    console.log('❌ API Test Failed:');
    console.log(`   Error: ${error.message}`);
    console.log('\n🔍 Troubleshooting:');
    console.log('   - Make sure the API server is running (npm run dev)');
    console.log('   - Check if MongoDB is running');
    console.log('   - Verify the API is accessible at http://localhost:3000');
  }
}

// Check if fetch is available (Node.js 18+)
if (typeof fetch === 'undefined') {
  console.log('❌ This test requires Node.js 18+ or install node-fetch package');
  console.log('   Run: npm install node-fetch');
  process.exit(1);
}

testAPI();
