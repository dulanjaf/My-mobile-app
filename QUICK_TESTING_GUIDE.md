# Quick Testing Guide - Food App with API Integration

## ✅ What's Been Completed

### Backend (Node.js + MongoDB)
- ✅ Food CRUD API endpoints
- ✅ 8 food items in MongoDB database
- ✅ Authentication with JWT tokens
- ✅ Admin account: `ddd@gmail.com` / `123`

### Frontend (Flutter)
- ✅ User dashboard fetches food items from API
- ✅ Admin dashboard has full CRUD (Add/Edit/Delete)
- ✅ Both dashboards show the same items from MongoDB
- ✅ Loading indicators while fetching
- ✅ Error handling with notifications

---

## 🧪 Testing Steps

### Test 1: User Dashboard - View Food Items

**Steps:**
1. Start the app: `flutter run`
2. Login as regular user (any credentials except admin)
3. You should see:
   - Loading spinner briefly
   - 8 food items appear in grid
   - Categories: All, Pizza, Burger, Chinese, Dessert

**Expected Result:**
```
✓ Items load without error
✓ Grid displays all 8 items
✓ Items have: Name, Description, Price, Rating, Image
```

---

### Test 2: User Dashboard - Filter by Category

**Steps:**
1. In user dashboard, tap "Pizza" category button
2. Should show only pizza items:
   - Margherita Pizza ($13.99)
   - Pepperoni Pizza ($14.99)
3. Tap "Burger" category
4. Should show only burgers:
   - Chicken Burger ($10.99)
   - Beef Burger ($12.99)
5. Tap "All" to reset

**Expected Result:**
```
✓ Filtering works correctly
✓ Only items in category appear
✓ "All" shows everything again
```

---

### Test 3: Admin Dashboard - Add Food Item

**Steps:**
1. Logout from user account
2. Go to Admin Login Screen
3. Enter credentials: `ddd@gmail.com` / `123`
4. Tap "Food Items" in sidebar
5. Click "Add New Item" button
6. Fill form:
   - Name: "Garlic Bread"
   - Description: "Crispy with garlic butter"
   - Price: "4.99"
   - Category: "Appetizer"
7. Click "Add" button

**Expected Result:**
```
✓ Success message appears
✓ New item appears in Food Items list
✓ Item has all entered details
```

---

### Test 4: Admin Dashboard - Edit Food Item

**Steps:**
1. In Admin Food Items view, find "Margherita Pizza"
2. Click the Edit icon (pencil) on the item
3. Edit dialog appears with current values
4. Change price from 13.99 to 13.49
5. Click "Update" button

**Expected Result:**
```
✓ Success message appears
✓ Item price updates to $13.49
✓ Change reflects immediately
```

---

### Test 5: Admin Dashboard - Delete Food Item

**Steps:**
1. In Admin Food Items view, find an item to delete
2. Click the Delete icon (trash can)
3. Confirmation dialog appears
4. Click "Delete" button to confirm

**Expected Result:**
```
✓ Success message appears
✓ Item disappears from list
✓ Item count decreases by 1
```

---

### Test 6: Data Sync Between Dashboards

**Steps:**
1. **Admin view**: Add a new item "Spring Rolls" ($5.99, Chinese)
2. **User view**: Go to user dashboard
3. **User view**: Tap "Chinese" category
4. Look for "Spring Rolls" in the list

**Expected Result:**
```
✓ New item appears in user dashboard
✓ Item shows in correct category
✓ Both dashboards show same data
```

---

### Test 7: Error Handling

**Steps:**
1. Disconnect internet/network
2. Try to load user dashboard
3. Wait for timeout
4. Should see error notification

**Expected Result:**
```
✓ Error message displays clearly
✓ App doesn't crash
✓ Can retry when network returns
```

---

## 📊 Database Content

### Current Items in MongoDB:
```
1. Margherita Pizza - $13.99 (Pizza) ⭐ 4.7
2. Pepperoni Pizza - $14.99 (Pizza) ⭐ 4.8
3. Chicken Burger - $10.99 (Burger) ⭐ 4.6
4. Beef Burger - $12.99 (Burger) ⭐ 4.9
5. Fried Rice - $9.49 (Chinese) ⭐ 4.5
6. Chow Mein - $9.99 (Chinese) ⭐ 4.7
7. Chocolate Cake - $6.99 (Dessert) ⭐ 4.8
8. Cheesecake - $7.99 (Dessert) ⭐ 4.9
```

---

## 🔧 Troubleshooting

### Issue: Food items not loading in user dashboard

**Solution:**
```bash
1. Check backend is running: npm start (in food_app_backend)
2. Verify MongoDB connection (check console for logs)
3. Try restarting the app: flutter run
4. Check network - both app and backend must be on same network
```

### Issue: Admin login fails

**Solution:**
```bash
1. Verify admin account exists:
   - Email: ddd@gmail.com
   - Password: 123
2. Check backend logs for auth errors
3. Ensure JWT token is being generated correctly
```

### Issue: Add/Edit/Delete buttons not working

**Solution:**
```bash
1. Verify admin is logged in (token should exist)
2. Check backend console for API errors
3. Verify MongoDB connection
4. Try logging out and back in
```

### Issue: User dashboard shows loading forever

**Solution:**
```bash
1. Check network connectivity
2. Verify backend is running on port 5001
3. Check backend console for /foods/all endpoint errors
4. Restart backend: npm start
```

---

## 🚀 API Endpoints Being Used

### Public Endpoints (No Authentication)
```
GET /api/foods/all
- Returns: Array of all 8 food items
- Used by: User dashboard (home_screen.dart)
```

### Admin Endpoints (Requires Token)
```
POST /api/foods
- Create new food item
- Body: {name, description, price, category}
- Used by: Admin dashboard add dialog

PUT /api/foods/:id
- Update existing food item
- Body: {name, description, price, category}
- Used by: Admin dashboard edit dialog

DELETE /api/foods/:id
- Delete food item by ID
- Used by: Admin dashboard delete button
```

---

## 📱 File Locations

**Frontend Code:**
- User Dashboard: `food_app/lib/screens/home_screen.dart` ✅ Updated
- Admin Dashboard: `food_app/lib/screens/admin_home_screen_new.dart` ✅ Complete
- API Service: `food_app/lib/services/api_service.dart` ✅ All methods
- Models: `food_app/lib/models/food_item.dart` ✅ Complete

**Backend Code:**
- Food Controller: `food_app_backend/controllers/foodController.js` ✅ Complete
- Food Routes: `food_app_backend/routes/foodRoutes.js` ✅ Complete
- Food Model: `food_app_backend/models/FoodItem.js` ✅ Schema complete

---

## 🎯 Key Features Verified

- [x] User dashboard loads items from MongoDB via API
- [x] Admin can add new food items
- [x] Admin can edit existing items
- [x] Admin can delete items
- [x] Changes persist in MongoDB
- [x] Both dashboards show same data
- [x] Category filtering works
- [x] Loading indicators show
- [x] Error handling works
- [x] Authentication works (admin token)

---

## 💡 Next Steps (Optional)

1. **Test on Physical Device**: Run `flutter run` on Android/iOS device
2. **Test Cart Functionality**: Add items to cart from user dashboard
3. **Test Checkout**: Complete order process with cart items
4. **Test Order History**: View past orders
5. **Performance**: Test with 100+ items in database

---

## ✉️ Questions or Issues?

If you encounter any problems:
1. Check the error message/logs carefully
2. Verify backend is running: `node server.js` in `food_app_backend`
3. Check MongoDB connection is active
4. Restart the Flutter app
5. Check network connectivity between app and backend

Good luck testing! 🎉
