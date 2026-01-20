# Admin Login & Food Management - Quick Test Guide

## ✅ Current Status

- ✅ Backend running on port 5001
- ✅ MongoDB connected
- ✅ Admin account: `ddd@gmail.com` / `123` 
- ✅ 8 sample food items in database
- ✅ All API endpoints working
- ✅ Admin Dashboard with full CRUD functionality

---

## 🧪 Step-by-Step Testing

### Test 1: Admin Login

**Steps:**
1. Run Flutter app
2. On choice screen, click **"Admin"**
3. Enter credentials:
   - **Email:** `ddd@gmail.com`
   - **Password:** `123`
4. Click **"Admin Login"**

**Expected Result:**
- ✅ Green notification: "Admin login successful!"
- ✅ Navigate to Admin Dashboard
- ✅ See Dashboard, Food Items, and Orders tabs
- ✅ Admin email displayed in sidebar

---

### Test 2: View Food Items

**Steps:**
1. After successful login
2. Click **"Food Items"** tab
3. Scroll through the list

**Expected Result:**
- ✅ See 8 food items in grid layout:
  - Margherita Pizza ($8.99)
  - Pepperoni Pizza ($9.99)
  - Chicken Burger ($7.99)
  - Beef Burger ($8.99)
  - Fried Rice ($6.99)
  - Chow Mein ($7.49)
  - Chocolate Cake ($5.99)
  - Cheesecake ($6.99)
- ✅ Each card shows: Name, Price, Category
- ✅ Edit and Delete buttons visible on each card

---

### Test 3: Add New Food Item

**Steps:**
1. Click **"Food Items"** tab
2. Click **"Add Item"** button (green button, top-right)
3. Fill in the form:
   - **Food Name:** `Garlic Bread`
   - **Description:** `Crispy garlic bread with cheese`
   - **Price:** `4.99`
   - **Category:** `Pizza`
4. Click **"Add"** button

**Expected Result:**
- ✅ Dialog closes
- ✅ Green notification: "Food item added successfully!"
- ✅ New item appears in the grid
- ✅ Item stored in MongoDB database

**Verify in MongoDB:**
```
Name: "Garlic Bread"
Price: 4.99
Category: "Pizza"
Description: "Crispy garlic bread with cheese"
```

---

### Test 4: Edit Food Item

**Steps:**
1. Find an existing food item (e.g., "Pepperoni Pizza")
2. Click **blue Edit icon** on the card
3. Change values:
   - **Price:** `10.99` (was $9.99)
   - **Rating:** `4.9`
4. Click **"Update"** button

**Expected Result:**
- ✅ Dialog closes
- ✅ Green notification: "Food item updated successfully!"
- ✅ Price updated in the grid ($10.99)
- ✅ Changes saved to MongoDB

**Verify in MongoDB:**
```
Price updated to: 10.99
Rating updated to: 4.9
```

---

### Test 5: Delete Food Item

**Steps:**
1. Find the newly added "Garlic Bread" item
2. Click **red Delete icon** on the card
3. Confirmation dialog appears
4. Click **"Delete"** button (red)

**Expected Result:**
- ✅ Confirmation dialog shows
- ✅ After deletion, green notification: "Food item deleted successfully!"
- ✅ Item removed from grid
- ✅ Item deleted from MongoDB

---

### Test 6: Verify MongoDB Changes

**Using MongoDB Atlas:**
1. Go to: https://www.mongodb.com/cloud/atlas
2. Login to your account
3. Go to Cluster → Collections → FoodFlutter → FoodItem
4. You should see:
   - ✅ All original items
   - ✅ New "Garlic Bread" item (after Test 3)
   - ✅ Price update on "Pepperoni Pizza" (after Test 4)
   - ✅ "Garlic Bread" item removed (after Test 5)

---

## 🔑 Database Operations

### Current Food Items in MongoDB

```javascript
[
  {
    "name": "Margherita Pizza",
    "price": 8.99,
    "category": "Pizza",
    "description": "Classic pizza with tomato, mozzarella, and basil",
    "rating": 4.5,
    "available": true
  },
  {
    "name": "Pepperoni Pizza",
    "price": 9.99,  // Updated to 10.99 in Test 4
    "category": "Pizza",
    "rating": 4.8,
    "available": true
  },
  // ... 6 more items
]
```

---

## 📊 API Test with Curl

### Test Add Food Item
```bash
# Get token first (login)
$body = @{ email = "ddd@gmail.com"; password = "123" } | ConvertTo-Json
$response = curl -Method POST "http://localhost:5001/api/admin/login" `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body | ConvertFrom-Json
$token = $response.token

# Now create food item using token
$foodBody = @{
  "name": "Spicy Burger"
  "description": "Very spicy beef burger"
  "price": 9.99
  "category": "Burger"
} | ConvertTo-Json

curl -Method POST "http://localhost:5001/api/foods" `
  -Headers @{
    "Content-Type"="application/json"
    "Authorization"="Bearer $token"
  } `
  -Body $foodBody
```

---

## ✨ What Each Feature Does

### Dashboard Tab
- Shows total orders count
- Shows total revenue
- Shows pending orders
- Shows order status breakdown chart

### Food Items Tab
- **View:** Grid display of all food items
- **Add:** Create new food item (stores in MongoDB)
- **Edit:** Update existing item details and price
- **Delete:** Remove item from database

### Orders Tab
- View all customer orders
- See order details (items, price, address)
- Update order status (pending → confirmed → preparing → ready → delivered)
- Customers see status updates in real-time

---

## 🎯 Success Checklist

After completing all tests:

- ✅ Admin login works with ddd@gmail.com / 123
- ✅ Can view all food items
- ✅ Can add new food item
- ✅ Can edit existing item
- ✅ Can delete item
- ✅ Changes appear immediately in UI
- ✅ Changes saved to MongoDB
- ✅ Notifications show for all operations
- ✅ No errors in console
- ✅ Admin dashboard is responsive

---

## 🐛 Common Issues

### Issue: "Invalid email or password"
**Solution:** 
- Check email is exactly: `ddd@gmail.com`
- Check password is exactly: `123`
- Case sensitive!

### Issue: Food item won't add/edit/delete
**Solution:**
- Make sure admin is logged in with valid token
- Backend must be running
- Check network connection

### Issue: "Connection timeout"
**Solution:**
- Verify backend is running: `npm start`
- Check MongoDB is connected
- Port 5001 should show in `netstat -ano | findstr :5001`

### Issue: MongoDB changes not visible
**Solution:**
- Refresh MongoDB Atlas page
- Wait a few seconds (data replication)
- Check correct database/collection
- Verify correct admin account

---

## 📝 Sample Test Data

### Test Food Item 1 (Add)
```
Name: "Garlic Bread"
Description: "Crispy garlic bread with cheese"
Price: 4.99
Category: "Pizza"
Rating: 0
```

### Test Food Item 2 (Edit)
```
Edit: "Pepperoni Pizza"
New Price: 10.99
New Rating: 4.9
```

---

## 🚀 Next Steps

1. ✅ Test all CRUD operations (Add, Edit, Delete)
2. ✅ Verify MongoDB stores changes
3. ✅ Test from different browsers/devices
4. ✅ Test user placing orders (should use updated prices)
5. ✅ Deploy to production when ready

---

## 📞 Support

If anything doesn't work:

1. Check backend is running: `npm start`
2. Check credentials: `ddd@gmail.com` / `123`
3. Check MongoDB connection
4. Check network connectivity
5. Look for error messages in:
   - Flutter console output
   - Backend terminal
   - Browser developer console

---

**Ready to test! All systems operational.** 🎉
