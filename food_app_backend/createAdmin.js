// Script to create admin account
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Admin = require('./models/Admin');

dotenv.config();

const createAdmin = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URI, {
      useNewUrlParser: true,
      useUnifiedTopology: true,
    });

    console.log('Connected to MongoDB');

    // Check if admin exists
    const existingAdmin = await Admin.findOne({ email: 'ddd@gmail.com' });
    if (existingAdmin) {
      console.log('Admin already exists!');
      await mongoose.disconnect();
      return;
    }

    // Create new admin
    const admin = new Admin({
      email: 'ddd@gmail.com',
      password: '123',
      name: 'Admin',
    });

    await admin.save();
    console.log('✅ Admin account created successfully!');
    console.log('Email: ddd@gmail.com');
    console.log('Password: 123');

    await mongoose.disconnect();
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
};

createAdmin();
