# Food Delivery App - Complete Setup Guide

## ✅ Backend Setup (Node.js + MongoDB)

### Backend Features:
1. **User Management**
   - Signup with name, email, password, phone, address
   - Login with email and password
   - User data saved to MongoDB
   - Password hashing with bcryptjs

2. **User Routes**
   - POST `/api/users/signup` - Register new user
   - POST `/api/users/login` - User login
   - GET `/api/users/profile` - Get user profile (Protected)
   - PUT `/api/users/profile` - Update profile (Protected)

3. **Food Management**
   - GET `/api/foods/all` - Get all food items
   - GET `/api/foods/category/:category` - Get by category
   - POST `/api/foods` - Create food (Admin only)
   - PUT `/api/foods/:id` - Update food (Admin only)
   - DELETE `/api/foods/:id` - Delete food (Admin only)

4. **Order Management**
   - POST `/api/orders/create` - Create order
   - GET `/api/orders/:id` - Get order
   - GET `/api/orders` - Get all orders (Admin only)
   - PUT `/api/orders/:id` - Update order status (Admin only)
   - DELETE `/api/orders/:id` - Delete order (Admin only)

5. **Admin Management**
   - POST `/api/admin/signup` - Admin registration
   - POST `/api/admin/login` - Admin login
   - GET `/api/admin/profile` - Admin profile (Protected)

### MongoDB Collections:
- `users` - Customer users with hashed passwords
- `fooditems` - Food menu items
- `orders` - Customer orders
- `admins` - Admin users

### Backend Running On:
- **URL**: http://localhost:5001
- **MongoDB**: Connected ✅
- **Start Command**: `npm start`

---

## ✅ Flutter App Features

### 1. **Authentication Screens**
   - **Choice Screen**: Select between Customer or Admin
   - **Customer Login**: Login/Signup with API integration
   - **Admin Login**: Admin panel access (d@gmail.com / 123)

### 2. **Customer Features**
   - Browse food items with beautiful UI
   - Filter by categories (All, Pizza, Burger, Chinese, Dessert)
   - View popular items
   - Add items to cart
   - View cart with price breakdown
   - **Toast Notifications** for login/signup success
   - Logout button

### 3. **Admin Panel**
   - Dashboard with statistics
   - Food items management
   - Orders management
   - Statistics view
   - Settings

### 4. **Toast Notifications**
   - Success: Green background for login/signup
   - Error: Red background for failures
   - Uses `fluttertoast` package

### 5. **API Integration**
   - ApiService class for all API calls
   - User signup with MongoDB storage
   - User login with credentials verification
   - Error handling with toast messages

---

## 📱 Test Credentials

### Customer Login:
- **Email**: Any registered email (use signup to create)
- **Example**: `test@gmail.com` / `password123`

### Admin Login:
- **Email**: `d@gmail.com`
- **Password**: `123`

---

## 🚀 How to Run

### 1. **Start Backend**
```bash
cd "C:\Users\User\Documents\Software Projects\Food App\food_app_backend"
npm start
```
Backend will run on: `http://localhost:5001`

### 2. **Start Flutter App**
```bash
cd "C:\Users\User\Documents\Software Projects\Food App\food_app"
flutter run -d emulator-5554
```

### 3. **Key Files**

**Backend:**
- `server.js` - Main server file
- `models/User.js` - User model with password hashing
- `controllers/userController.js` - User signup/login logic
- `routes/userRoutes.js` - User routes
- `middleware/auth.js` - JWT authentication

**Flutter:**
- `lib/services/api_service.dart` - API client
- `lib/screens/login_screen.dart` - Login with API
- `lib/screens/signup_screen.dart` - Signup with API
- `lib/screens/choice_screen.dart` - Role selection
- `pubspec.yaml` - Dependencies (http, fluttertoast)

---

## ✨ What Was Fixed

1. **MongoDB Connection**
   - Fixed URL encoding issue with `@` symbol → `%40`
   - Connection now successful ✅

2. **User Registration**
   - Created User model with password hashing
   - User data now saves to MongoDB
   - Passwords are securely hashed with bcryptjs

3. **Login Integration**
   - Replaced local login with API calls
   - Users registered in MongoDB can login
   - Error handling with messages

4. **Toast Notifications**
   - Added fluttertoast package
   - Success messages for login/signup
   - Error messages for failures
   - Green (success) and red (error) colors

5. **Admin Panel**
   - Separate admin login screen
   - Admin credentials: d@gmail.com / 123
   - Full dashboard with management features

---

## 📦 Dependencies

### Backend (package.json)
- express - Web framework
- mongoose - MongoDB ODM
- bcryptjs - Password hashing
- jsonwebtoken - JWT auth
- multer - File uploads
- cors - Cross-origin
- dotenv - Environment variables

### Flutter (pubspec.yaml)
- http - HTTP client
- fluttertoast - Toast notifications
- All material design components

---

## 🎯 Next Steps

1. Test signup with a new user
2. Verify data appears in MongoDB
3. Test login with registered credentials
4. Check toast notifications
5. Test admin panel with provided credentials
6. Add food items through backend
7. Test food browsing and cart functionality
