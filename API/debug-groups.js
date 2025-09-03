const mongoose = require('mongoose');
const Group = require('./models/Group');
const User = require('./models/User');

// Load environment variables
require('dotenv').config();

// Connect to MongoDB
const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/splitwithme');
    console.log(`MongoDB Connected: ${conn.connection.host}`);
  } catch (error) {
    console.error('Database connection failed:', error);
    process.exit(1);
  }
};

// Debug groups and users
const debugDatabase = async () => {
  try {
    console.log('🔍 DEBUGGING DATABASE STATE...\n');
    
    // Check users
    console.log('👥 USERS:');
    const users = await User.find({}).select('name email isActive isEmailVerified createdAt');
    console.log(`📊 Total users: ${users.length}`);
    
    if (users.length > 0) {
      users.forEach((user, index) => {
        console.log(`  ${index + 1}. ${user.name} (${user.email})`);
        console.log(`     ID: ${user._id}`);
        console.log(`     Active: ${user.isActive}, Verified: ${user.isEmailVerified}`);
        console.log(`     Created: ${user.createdAt}\n`);
      });
    } else {
      console.log('❌ No users found in database!\n');
    }
    
    // Check groups
    console.log('📦 GROUPS:');
    const groups = await Group.find({})
      .populate('members.user', 'name email')
      .populate('createdBy', 'name email');
    console.log(`📊 Total groups: ${groups.length}`);
    
    if (groups.length > 0) {
      groups.forEach((group, index) => {
        console.log(`  ${index + 1}. "${group.name}"`);
        console.log(`     ID: ${group._id}`);
        console.log(`     Created by: ${group.createdBy?.name || 'Unknown'} (${group.createdBy?._id})`);
        console.log(`     Currency: ${group.currency}, Category: ${group.category}`);
        console.log(`     Members (${group.members.length}):`);
        
        if (group.members.length > 0) {
          group.members.forEach((member, mIndex) => {
            console.log(`       ${mIndex + 1}. ${member.user?.name || 'Unknown'} (${member.user?._id})`);
            console.log(`          Role: ${member.role}, Active: ${member.isActive}`);
            console.log(`          Joined: ${member.joinedAt}`);
          });
        } else {
          console.log('       ❌ No members!');
        }
        
        console.log(`     Invite Code: ${group.inviteCode}`);
        console.log(`     Created: ${group.createdAt}\n`);
      });
    } else {
      console.log('❌ No groups found in database!\n');
    }
    
    // Check the specific group ID from the error
    const problemGroupId = '68b8a55b7a9720ad10cbf03f';
    console.log(`🎯 CHECKING SPECIFIC GROUP ID: ${problemGroupId}`);
    
    try {
      const specificGroup = await Group.findById(problemGroupId)
        .populate('members.user', 'name email')
        .populate('createdBy', 'name email');
      
      if (specificGroup) {
        console.log('✅ Group found!');
        console.log(`   Name: ${specificGroup.name}`);
        console.log(`   Created by: ${specificGroup.createdBy?.name} (${specificGroup.createdBy?._id})`);
        console.log(`   Members: ${specificGroup.members.length}`);
        specificGroup.members.forEach((member, index) => {
          console.log(`     ${index + 1}. ${member.user?.name} (${member.user?._id}) - ${member.role}, Active: ${member.isActive}`);
        });
      } else {
        console.log('❌ Group with this ID does NOT exist in database!');
        console.log('   This explains the "Group not found" error.');
      }
    } catch (error) {
      console.log('❌ Error checking specific group:', error.message);
      if (error.name === 'CastError') {
        console.log('   This is an invalid MongoDB ObjectId format.');
      }
    }
    
    console.log('\n🔍 COLLECTIONS IN DATABASE:');
    const collections = await mongoose.connection.db.listCollections().toArray();
    collections.forEach(collection => {
      console.log(`   - ${collection.name}`);
    });
    
    console.log('\n📈 DATABASE SUMMARY:');
    console.log(`   Users: ${users.length}`);
    console.log(`   Groups: ${groups.length}`);
    console.log(`   Database: ${mongoose.connection.name}`);
    console.log(`   Host: ${mongoose.connection.host}:${mongoose.connection.port}`);
    
  } catch (error) {
    console.error('❌ Error during debug:', error);
  }
};

// Check authentication and create test data if needed
const createTestData = async () => {
  try {
    console.log('\n🧪 CREATING TEST DATA...');
    
    // Check if we have any users
    const userCount = await User.countDocuments();
    if (userCount === 0) {
      console.log('❌ No users found. You need to register a user first!');
      console.log('💡 Go to your app and register/login to create a user account.');
      return;
    }
    
    // Get the first user
    const user = await User.findOne({});
    console.log(`👤 Using user: ${user.name} (${user._id})`);
    
    // Create a test group
    const testGroup = await Group.create({
      name: 'Debug Test Group',
      description: 'A test group created for debugging',
      currency: 'USD',
      category: 'friends',
      createdBy: user._id,
      members: [{
        user: user._id,
        role: 'admin',
        joinedAt: new Date(),
        isActive: true
      }]
    });
    
    await testGroup.populate('members.user', 'name email');
    await testGroup.populate('createdBy', 'name email');
    
    console.log('✅ Test group created successfully!');
    console.log(`   ID: ${testGroup._id}`);
    console.log(`   Name: ${testGroup.name}`);
    console.log(`   Members: ${testGroup.members.length}`);
    console.log(`   Invite Code: ${testGroup.inviteCode}`);
    
    // Test the isMember function
    const isMember = testGroup.isMember(user._id);
    console.log(`   isMember check: ${isMember}`);
    
    console.log('\n💡 You can now use this group ID in your app:', testGroup._id);
    
  } catch (error) {
    console.error('❌ Error creating test data:', error);
  }
};

// Main execution
const main = async () => {
  await connectDB();
  await debugDatabase();
  
  // Ask if user wants to create test data
  console.log('\n❓ Would you like to create test data? (This will help test the group functionality)');
  console.log('   If you have no groups, this will create a test group for you.');
  
  // For now, let's create test data automatically if no groups exist
  const groupCount = await Group.countDocuments();
  if (groupCount === 0) {
    await createTestData();
  }
  
  await mongoose.connection.close();
  console.log('\n🔌 Database connection closed');
  process.exit(0);
};

main();
