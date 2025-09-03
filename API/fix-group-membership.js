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

// Fix group membership
const fixGroupMembership = async () => {
  try {
    console.log('🔧 Starting group membership fix...');
    
    // Find all groups
    const groups = await Group.find({});
    console.log(`📊 Found ${groups.length} groups to check`);
    
    let fixedCount = 0;
    
    for (const group of groups) {
      console.log(`\n🔍 Checking group: ${group.name} (ID: ${group._id})`);
      console.log(`👤 Created by: ${group.createdBy}`);
      console.log(`👥 Current members: ${group.members.length}`);
      
      // Check if creator is in members list
      const creatorIsMember = group.members.some(member => 
        member.user.toString() === group.createdBy.toString() && member.isActive
      );
      
      if (!creatorIsMember) {
        console.log(`❌ Creator is not a member! Adding as admin...`);
        
        // Add creator as admin
        group.members.push({
          user: group.createdBy,
          role: 'admin',
          joinedAt: group.createdAt || new Date(),
          isActive: true
        });
        
        await group.save();
        fixedCount++;
        console.log(`✅ Fixed! Creator added as admin member.`);
      } else {
        console.log(`✅ Creator is already a member.`);
      }
    }
    
    console.log(`\n🎉 Membership fix completed!`);
    console.log(`📈 Fixed ${fixedCount} groups`);
    console.log(`✅ ${groups.length - fixedCount} groups were already correct`);
    
  } catch (error) {
    console.error('❌ Error fixing group membership:', error);
  }
};

// Main execution
const main = async () => {
  await connectDB();
  await fixGroupMembership();
  await mongoose.connection.close();
  console.log('🔌 Database connection closed');
  process.exit(0);
};

main();
