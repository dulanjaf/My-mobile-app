const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const dotenv = require('dotenv');
const path = require('path');

// Load environment variables
dotenv.config({ path: path.join(__dirname, '../.env') });

// Models
const Admin = require('../models/Admin');
const User = require('../models/User');
const FoodItem = require('../models/FoodItem');
const Order = require('../models/Order');

// MongoDB Connection
mongoose
  .connect(process.env.MONGODB_URI, {
    useNewUrlParser: true,
    useUnifiedTopology: true,
  })
  .then(() => {
    console.log('MongoDB connected successfully');
    initializeDatabase();
  })
  .catch((err) => {
    console.error('MongoDB connection error:', err.message);
    process.exit(1);
  });

// Initialize Database
async function initializeDatabase() {
  try {
    // Create Admin if not exists
    const adminExists = await Admin.findOne({ email: 'd@gmail.com' });
    if (!adminExists) {
      const adminPassword = await bcrypt.hash('123', 10);
      const admin = new Admin({
        email: 'd@gmail.com',
        password: adminPassword,
        name: 'Admin',
      });
      await admin.save();
      console.log('✓ Default admin created: d@gmail.com / 123');
    } else {
      console.log('✓ Admin already exists');
    }

    // Create sample food items if none exist
    const foodCount = await FoodItem.countDocuments();
    if (foodCount === 0) {
      const sampleFoods = [
        {
          name: 'Margherita Pizza',
          description: 'Classic pizza with tomato, mozzarella, and basil',
          price: 8.99,
          category: 'Pizza',
          rating: 4.5,
          available: true,
        },
        {
          name: 'Pepperoni Pizza',
          description: 'Pizza with pepperoni and mozzarella cheese',
          price: 9.99,
          category: 'Pizza',
          rating: 4.8,
          available: true,
        },
        {
          name: 'Chicken Burger',
          description: 'Crispy fried chicken with lettuce and tomato',
          price: 7.99,
          category: 'Burger',
          rating: 4.3,
          available: true,
        },
        {
          name: 'Beef Burger',
          description: 'Juicy beef patty with cheese and pickles',
          price: 8.99,
          category: 'Burger',
          rating: 4.6,
          available: true,
        },
        {
          name: 'Fried Rice',
          description: 'Delicious fried rice with vegetables and egg',
          price: 6.99,
          category: 'Chinese',
          rating: 4.4,
          available: true,
        },
        {
          name: 'Chow Mein',
          description: 'Crispy noodles with mixed vegetables',
          price: 7.49,
          category: 'Chinese',
          rating: 4.2,
          available: true,
        },
        {
          name: 'Chocolate Cake',
          description: 'Rich chocolate cake with chocolate frosting',
          price: 5.99,
          category: 'Dessert',
          rating: 4.9,
          available: true,
        },
        {
          name: 'Cheesecake',
          description: 'Creamy New York style cheesecake',
          price: 6.99,
          category: 'Dessert',
          rating: 4.7,
          available: true,
        },
      ];

      await FoodItem.insertMany(sampleFoods);
      console.log(`✓ Created ${sampleFoods.length} sample food items`);
    } else {
      console.log(`✓ Food items already exist (${foodCount} items)`);
    }

    console.log('\n✓ Database initialization complete!');
    console.log('\nCollections created:');
    console.log('  - Users');
    console.log('  - Admins');
    console.log('  - FoodItems');
    console.log('  - Orders');

    process.exit(0);
  } catch (error) {
    console.error('Error initializing database:', error.message);
    process.exit(1);
  }
}
