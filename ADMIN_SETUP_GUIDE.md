# Food App Admin Panel - Complete Setup Guide

## ✅ Admin Login Credentials

**Email:** `ddd@gmail.com`
**Password:** `123`

---

## 🎯 API Endpoints Reference

### Base URL
```
http://localhost:5001/api
```

---

## 👤 Admin Authentication Endpoints

### 1. Admin Login
**POST** `/admin/login`

**Request Body:**
```json
{
  "email": "ddd@gmail.com",
  "password": "123"
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "Logged in successfully",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "admin": {
    "id": "696e76dc9ec7c47bc0ffc25e",
    "email": "ddd@gmail.com",
    "name": "Admin"
  }
}
```

**Note:** Save the `token` - you'll need it for all admin operations!

---

### 2. Admin Signup (First Time)
**POST** `/admin/signup`

**Request Body:**
```json
{
  "email": "admin@example.com",
  "password": "password123",
  "name": "Admin Name"
}
```

---

## 🍽️ Food Item Endpoints

### 3. Get All Food Items (Public)
**GET** `/foods/all`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "_id": "696df8ae910d8bc0c0f7a84f",
      "name": "Margherita Pizza",
      "description": "Classic pizza with tomato, mozzarella, and basil",
      "price": 8.99,
      "category": "Pizza",
      "rating": 4.5,
      "imagePath": null,
      "available": true,
      "createdAt": "2026-01-19T09:26:06.071Z",
      "updatedAt": "2026-01-19T09:26:06.071Z"
    },
    ...
  ]
}
```

---

### 4. Get Food By Category (Public)
**GET** `/foods/category/{category}`

**Example:**
```
GET /foods/category/Pizza
GET /foods/category/Burger
GET /foods/category/Chinese
GET /foods/category/Dessert
```

---

### 5. Get Single Food Item (Public)
**GET** `/foods/{id}`

**Example:**
```
GET /foods/696df8ae910d8bc0c0f7a84f
```

---

### 6. Create Food Item (Admin) ⭐
**POST** `/foods`

**Headers:**
```
Content-Type: application/json
Authorization: Bearer {your_token_here}
```

**Request Body:**
```json
{
  "name": "New Pizza",
  "description": "Delicious new pizza with special toppings",
  "price": 12.99,
  "category": "Pizza",
  "rating": 0
}
```

**Response:**
```json
{
  "success": true,
  "message": "Food item created successfully",
  "data": {
    "_id": "new-item-id",
    "name": "New Pizza",
    "description": "Delicious new pizza with special toppings",
    "price": 12.99,
    "category": "Pizza",
    "rating": 0,
    "available": true,
    "createdAt": "2026-01-19T...",
    "updatedAt": "2026-01-19T..."
  }
}
```

**Valid Categories:**
- Pizza
- Burger
- Chinese
- Dessert

---

### 7. Update Food Item (Admin) ⭐
**PUT** `/foods/{id}`

**Headers:**
```
Content-Type: application/json
Authorization: Bearer {your_token_here}
```

**Request Body:**
```json
{
  "name": "Updated Pizza",
  "description": "Updated description",
  "price": 14.99,
  "category": "Pizza",
  "rating": 4.8,
  "available": true
}
```

**Response:**
```json
{
  "success": true,
  "message": "Food item updated successfully",
  "data": {
    "_id": "item-id",
    "name": "Updated Pizza",
    "description": "Updated description",
    "price": 14.99,
    ...
  }
}
```

---

### 8. Delete Food Item (Admin) ⭐
**DELETE** `/foods/{id}`

**Headers:**
```
Authorization: Bearer {your_token_here}
```

**Response:**
```json
{
  "success": true,
  "message": "Food item deleted successfully",
  "data": {
    "_id": "item-id",
    "name": "Deleted Pizza",
    ...
  }
}
```

---

## 🧪 Testing with Curl

### Step 1: Admin Login
```bash
curl -X POST http://localhost:5001/api/admin/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"ddd@gmail.com\",\"password\":\"123\"}"
```

**Save the token from response!**

### Step 2: Create Food Item
```bash
curl -X POST http://localhost:5001/api/foods \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d "{\"name\":\"Spicy Pizza\",\"description\":\"Very spicy\",\"price\":13.99,\"category\":\"Pizza\",\"rating\":0}"
```

### Step 3: Get All Foods
```bash
curl http://localhost:5001/api/foods/all
```

### Step 4: Update Food Item
```bash
curl -X PUT http://localhost:5001/api/foods/FOOD_ID_HERE \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d "{\"name\":\"Super Spicy Pizza\",\"price\":14.99,\"rating\":4.5}"
```

### Step 5: Delete Food Item
```bash
curl -X DELETE http://localhost:5001/api/foods/FOOD_ID_HERE \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

## 📱 Flutter App Implementation

### In your Flutter app (ApiService), these methods are ready:

```dart
// Get all food items
static Future<List<dynamic>> getFoodItems() async { ... }

// Create food item (requires token)
static Future<Map<String, dynamic>> createFoodItem({
  required String name,
  required String description,
  required double price,
  required String category,
  required String token,
}) async { ... }

// Update food item (requires token)
static Future<Map<String, dynamic>> updateFoodItem({
  required String foodId,
  required String name,
  required String description,
  required double price,
  required String category,
  required String token,
}) async { ... }

// Delete food item (requires token)
static Future<Map<String, dynamic>> deleteFoodItem({
  required String foodId,
  required String token,
}) async { ... }
```

---

## 🖥️ Admin Dashboard Flow

1. **Open Flutter App**
2. **Click "Admin"** on the choice screen
3. **Login with:**
   - Email: `ddd@gmail.com`
   - Password: `123`
4. **You'll see Admin Dashboard with:**
   - Dashboard tab (stats)
   - Food Items tab (add, edit, delete)
   - Orders tab (manage orders)

---

## 📊 Food Item Schema

```javascript
{
  _id: ObjectId,
  name: String (required),
  description: String (required),
  price: Number (required, min: 0),
  category: String (enum: ["Pizza", "Burger", "Chinese", "Dessert"]),
  rating: Number (0-5),
  imagePath: String (optional),
  available: Boolean (default: true),
  createdAt: Date,
  updatedAt: Date
}
```

---

## ⚡ Quick Checklist

- ✅ Backend running on port 5001
- ✅ MongoDB connected
- ✅ Admin account created: `ddd@gmail.com` / `123`
- ✅ All API endpoints working
- ✅ Food items in database (8 sample items)
- ✅ CRUD operations ready

---

## 🔑 Key Information

| Item | Value |
|------|-------|
| Backend URL | http://localhost:5001/api |
| Admin Email | ddd@gmail.com |
| Admin Password | 123 |
| Valid Categories | Pizza, Burger, Chinese, Dessert |
| Token Expiry | 7 days |
| Database | MongoDB Atlas |

---

## ❓ Troubleshooting

### "Invalid email or password"
- Check email and password are exact match
- Admin should be: `ddd@gmail.com` / `123`
- Run `node resetAdmin.js` to recreate admin

### "Connection timeout"
- Make sure backend is running: `npm start`
- Check MongoDB connection in .env

### "Token expired"
- Login again to get new token
- Token valid for 7 days

### "Food item not found"
- Use correct food ID from MongoDB
- Check ID is valid ObjectId format

---

## 🚀 Next Steps

1. ✅ Test admin login with `ddd@gmail.com` / `123`
2. ✅ Create a new food item
3. ✅ Edit an existing food item
4. ✅ Delete a food item
5. ✅ Check MongoDB to verify changes
6. ✅ Test from Flutter app UI

---

**Everything is ready! Test the admin login and food management now.**
