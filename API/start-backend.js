#!/usr/bin/env node

// Quick start script for SplitWithMe API
const { spawn } = require('child_process');
const fs = require('fs');
const path = require('path');

console.log('🚀 Starting SplitWithMe Backend API...\n');

// Check if .env file exists
const envPath = path.join(__dirname, '.env');
if (!fs.existsSync(envPath)) {
  console.log('⚠️  No .env file found!');
  console.log('📝 Creating .env file from config.env...\n');
  
  try {
    fs.copyFileSync(path.join(__dirname, 'config.env'), envPath);
    console.log('✅ .env file created successfully!');
    console.log('📝 Please edit .env file with your MongoDB URI and email settings.\n');
  } catch (error) {
    console.error('❌ Failed to create .env file:', error.message);
    process.exit(1);
  }
}

// Check if node_modules exists
const nodeModulesPath = path.join(__dirname, 'node_modules');
if (!fs.existsSync(nodeModulesPath)) {
  console.log('📦 Installing dependencies...\n');
  
  const installProcess = spawn('npm', ['install'], {
    stdio: 'inherit',
    shell: true,
    cwd: __dirname
  });
  
  installProcess.on('close', (code) => {
    if (code === 0) {
      console.log('\n✅ Dependencies installed successfully!');
      startServer();
    } else {
      console.error('\n❌ Failed to install dependencies');
      process.exit(1);
    }
  });
} else {
  startServer();
}

function startServer() {
  console.log('\n🌟 Starting development server...\n');
  
  const serverProcess = spawn('npm', ['run', 'dev'], {
    stdio: 'inherit',
    shell: true,
    cwd: __dirname
  });
  
  serverProcess.on('close', (code) => {
    console.log(`\n🛑 Server stopped with code ${code}`);
  });

  // Handle Ctrl+C gracefully
  process.on('SIGINT', () => {
    console.log('\n\n👋 Shutting down server...');
    serverProcess.kill('SIGINT');
    process.exit(0);
  });
}
