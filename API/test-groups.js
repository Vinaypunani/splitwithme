const http = require('http');

// Test data
const testGroup = {
  name: 'Test Group',
  description: 'A test group',
  currency: 'USD',
  category: 'friends'
};

// Make a test request
const postData = JSON.stringify(testGroup);

const options = {
  hostname: 'localhost',
  port: 3000,
  path: '/api/groups',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(postData),
    // You'll need to add a valid JWT token here
    'Authorization': 'Bearer YOUR_JWT_TOKEN_HERE'
  }
};

console.log('Testing Group API...');
console.log('Request data:', testGroup);

const req = http.request(options, (res) => {
  console.log(`Status: ${res.statusCode}`);
  console.log(`Headers:`, res.headers);
  
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    console.log('Response:', data);
    try {
      const parsed = JSON.parse(data);
      console.log('Parsed response:', JSON.stringify(parsed, null, 2));
    } catch (e) {
      console.log('Could not parse response as JSON');
    }
  });
});

req.on('error', (e) => {
  console.error(`Problem with request: ${e.message}`);
});

req.write(postData);
req.end();
