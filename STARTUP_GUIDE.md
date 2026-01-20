# Food App - Setup & Startup Guide

## 🚀 Quick Start

### Step 1: Start the Backend Server

Open a terminal and navigate to the backend folder:

```bash
cd "C:\Users\User\Documents\Software Projects\Food App\food_app_backend"
```

Install dependencies (if not already installed):

```bash
npm install
```

Start the server:

```bash
npm start
```

You should see:
```
MongoDB connected successfully
Server running on port 5001
```

**DO NOT close this terminal** - keep it running while testing the app.

---

### Step 2: Start the Flutter App

Open another terminal and navigate to the Flutter app folder:

```bash
cd "C:\Users\User\Documents\Software Projects\Food App\food_app"
```

Run the Flutter app:

```bash
flutter run
```

Choose your device (Windows, Android emulator, etc.)

---

## ⚙️ Configuration

### Backend URL in Flutter

The Flutter app is configured to connect to:
- **Local Machine (Windows)**: `http://localhost:5001/api`
- **Port**: 5001

The `.env` file in the backend contains:
```
MONGODB_URI=mongodb+srv://admin:FHdulanja%40321@foodapp.iiz2mnj.mongodb.net/FoodFlutter
PORT=5001
JWT_SECRET=your_jwt_secret_key_change_this
```

---

## 🔐 Testing Login/Signup

### Create Admin Account

1. Open Postman or use curl
2. POST request to: `http://localhost:5001/api/admin/signup`
3. Body (JSON):
```json
{
  "email": "admin@example.com",
  "password": "admin123",
  "name": "Admin"
}
```

### Test User Signup in App

1. Open Flutter app
2. Choose "User" option
3. Click "Sign Up"
4. Fill in details:
   - Name: John Doe
   - Email: john@example.com
   - Phone: 1234567890
   - Password: password123
   - Confirm: password123
5. Click Sign Up

You should see: **"Registration successful! Please login"** ✅

### Test User Login

1. Click "Login"
2. Enter email: john@example.com
3. Enter password: password123
4. Click Login

You should see: **"Login successful! Welcome John Doe"** ✅

### Test Admin Login

1. Choose "Admin" option
2. Enter email: admin@example.com
3. Enter password: admin123
4. Click Login

You should see: **"Admin login successful!"** ✅

---

## 🛠️ Troubleshooting

### Error: "Connection timeout - Server not responding"

**Solution**: Make sure backend is running on port 5001
```bash
npm start
# Should show "Server running on port 5001"
```

### Error: "Cannot connect to server"

**Solution**: Check if MongoDB is connected
- Verify internet connection
- Check MongoDB Atlas credentials in `.env`

### Backend won't start

**Solution**: Check for missing dependencies
```bash
npm install
npm start
```

---

## 📱 Device-Specific Configuration

### For Android Emulator

If using Android emulator, change the URL in `api_service.dart`:
```dart
static const String baseUrl = 'http://10.0.2.2:5001/api';
```

### For Physical Android Device

Use your PC's local IP address (e.g., `192.168.x.x`):
```dart
static const String baseUrl = 'http://192.168.1.100:5001/api';
```

### For Windows/Web

Use localhost (current configuration):
```dart
static const String baseUrl = 'http://localhost:5001/api';
```

---

## 📊 API Endpoints

### User Endpoints
- `POST /api/users/signup` - Register new user
- `POST /api/users/login` - Login user
- `GET /api/users/profile` - Get user profile (requires token)
- `PUT /api/users/profile` - Update user profile (requires token)

### Admin Endpoints
- `POST /api/admin/signup` - Create admin
- `POST /api/admin/login` - Admin login
- `GET /api/admin/profile` - Get admin profile (requires token)
- `GET /api/admin/dashboard/stats` - Get dashboard stats (requires token)

### Order Endpoints
- `POST /api/orders/create` - Create order
- `GET /api/orders` - Get all orders (admin, requires token)
- `GET /api/orders/status/filter?status=pending` - Filter orders by status
- `PUT /api/orders/:id` - Update order status (admin, requires token)

---

## ✅ All Fixed Issues

✅ Fixed backend connection timeout errors
✅ Added proper error handling with clear messages
✅ Fixed login/signup validation
✅ Admin login now uses backend API
✅ Cross-platform notifications (Windows compatible)
✅ Proper timeout handling (10 seconds)
✅ Better error messages for debugging

---

**Happy testing!** 🎉
