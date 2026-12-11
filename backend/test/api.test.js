const app = require('../src/server');
const http = require('http');

async function runTests() {
  const server = http.createServer(app);
  await new Promise((resolve) => server.listen(0, resolve));
  const port = server.address().port;
  const baseUrl = `http://localhost:${port}`;

  try {
    let res = await fetch(`${baseUrl}/api/health`);
    let data = await res.json();
    if (data.status !== 'healthy') {
      throw new Error('Health check should be healthy');
    }
    console.log('✓ Health check passed');

    // Verify unauthenticated OTP call is rejected (401)
    res = await fetch(`${baseUrl}/auth/email-otp/send`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'test@example.com' }),
    });
    if (res.status !== 401) {
      throw new Error(`Expected 401 for unauthenticated OTP request, got ${res.status}`);
    }
    console.log('✓ Unauthenticated OTP request properly rejected (401)');
    console.log('\nAll Backend OTP Utility Tests Passed! (2/2)');
  } catch (err) {
    console.error('Test failed:', err);
    process.exit(1);
  } finally {
    server.close();
  }
}

runTests();
