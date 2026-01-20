// Script to reset admin account with correct credentials
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Admin = require('./models/Admin');

dotenv.config();

const resetAdmin = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI, {
      useNewUrlParser: true,
      useUnifiedTopology: true,
    });

    console.log('Connected to MongoDB');

    // Delete existing admin if any
    await Admin.deleteOne({ email: 'ddd@gmail.com' });
    console.log('Deleted existing admin...');

    // Create new admin with correct credentials
    const admin = new Admin({
      email: 'ddd@gmail.com',
      password: '123',
      name: 'Admin',
    });

    await admin.save();
    console.log('✅ Admin account reset successfully!');
    console.log('Email: ddd@gmail.com');
    console.log('Password: 123');

    await mongoose.disconnect();
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
};

resetAdmin();
