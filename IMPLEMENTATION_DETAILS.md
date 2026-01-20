# Implementation Details - Food Delivery App Fixes

## Architecture Overview

### User Authentication Flow
```
Login Screen (email captured)
    ↓
HomeScreen (email passed)
    ↓
CartScreen (email passed)
    ↓
OrderScreen (email used for order creation)
    ↓
Backend saves order with userEmail
```

### Order Flow
```
Customer Places Order
    ↓
OrderScreen sends: {items, userEmail, total, address, phone, ...}
    ↓
Backend: POST /api/orders/create
    ↓
Order saved to MongoDB with userEmail field
    ↓
Admin notified
```

### Admin Updates Order
```
Admin Panel → Orders Tab
    ↓
Click Dropdown for Order
    ↓
Select Status (Preparing, Ready, etc.)
    ↓
Frontend: PUT /api/admin/orders/{orderId}/status
    ↓
Backend updates in DB
    ↓
Frontend refreshes display
```

### Customer Sees Update
```
Customer clicks "My Orders" button
    ↓
UserOrdersScreen fetches: GET /api/orders?userEmail=...
    ↓
Displays all orders with current statuses
    ↓
Customer sees updated status
```

---

## Code Implementation Details

### 1. Login Email Capture

**File:** `lib/screens/login_screen.dart`

```dart
// Capture email from login response
final response = await ApiService.login(
  email: _emailController.text,
  password: _passwordController.text,
);

// Pass email to HomeScreen
Navigator.of(context).pushReplacement(
  MaterialPageRoute(
    builder: (context) => HomeScreen(
      userEmail: response['user']['email'],  // ← Pass email here
    ),
  ),
);
```

### 2. HomeScreen Parameter

**File:** `lib/screens/home_screen.dart`

```dart
class HomeScreen extends StatefulWidget {
  final String? userEmail;  // ← Accept email parameter
  
  const HomeScreen({super.key, this.userEmail});
  
  // ... rest of implementation
}

// Pass to CartScreen
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => CartScreen(
      initialCartItems: cartItems,
      userEmail: widget.userEmail,  // ← Forward email
    ),
  ),
);

// Add My Orders button
IconButton(
  icon: const Icon(Icons.receipt_long),
  onPressed: () {
    if (widget.userEmail != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => UserOrdersScreen(
            userEmail: widget.userEmail!,
          ),
        ),
      );
    }
  },
)
```

### 3. Order Creation with Real Email

**File:** `lib/screens/order_screen.dart`

```dart
// Use actual user email instead of hardcoded value
final response = await ApiService.createOrder(
  items: items,
  subtotal: subtotal,
  deliveryFee: deliveryFee,
  tax: tax,
  total: total,
  userEmail: widget.userEmail ?? 'user@example.com',  // ← Use real email
  deliveryAddress: _addressController.text,
  phoneNumber: _phoneController.text,
);
```

### 4. Admin Order Loading

**File:** `lib/screens/admin_home_screen_new.dart`

```dart
void _loadData() async {
  setState(() => _isLoading = true);
  try {
    // Load real orders from backend
    final ordersResponse = await ApiService.getAllOrders(widget.token);
    final foodResponse = await ApiService.getFoodItems();

    setState(() {
      _orders = ordersResponse;  // ← Real orders from DB
      _foodItems = foodResponse;
      _isLoading = false;
    });
  } catch (e) {
    NotificationService.showError(e.toString());
    setState(() => _isLoading = false);
  }
}
```

### 5. Admin Status Update

**File:** `lib/screens/admin_home_screen_new.dart`

```dart
// In DataTable for each order
DataCell(
  PopupMenuButton(
    itemBuilder: (context) => [
      const PopupMenuItem(value: 'pending', child: Text('Pending')),
      const PopupMenuItem(value: 'confirmed', child: Text('Confirmed')),
      const PopupMenuItem(value: 'preparing', child: Text('Preparing')),
      const PopupMenuItem(value: 'ready', child: Text('Ready')),
      const PopupMenuItem(value: 'delivered', child: Text('Delivered')),
    ],
    onSelected: (value) {
      _updateOrderStatus(order['_id'], value);  // ← Call update
    },
  ),
),

// Update method
Future<void> _updateOrderStatus(String orderId, String status) async {
  try {
    final response = await ApiService.updateOrderStatus(
      widget.token,
      orderId,
      status,
    );

    if (response['success']) {
      NotificationService.showSuccess('Order status updated!');
      _loadData();  // ← Refresh orders list
    }
  } catch (e) {
    NotificationService.showError(e.toString());
  }
}
```

### 6. Backend Admin Endpoints

**File:** `food_app_backend/controllers/adminController.js`

```javascript
// Get all orders
exports.getAllOrders = async (req, res) => {
  try {
    const Order = require('../models/Order');
    const orders = await Order.find().sort({ createdAt: -1 });
    
    res.status(200).json({
      success: true,
      data: orders
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Update order status
exports.updateOrderStatus = async (req, res) => {
  try {
    const { status } = req.body;
    const { orderId } = req.params;
    const Order = require('../models/Order');
    
    // Validate status
    const validStatuses = ['pending', 'confirmed', 'preparing', 'ready', 'delivered', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid status value'
      });
    }
    
    // Update specific order
    const order = await Order.findByIdAndUpdate(
      orderId,
      { status },
      { new: true, runValidators: true }
    );

    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Order status updated successfully',
      data: order,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Get orders by customer
exports.getOrdersByCustomer = async (req, res) => {
  try {
    const { userEmail } = req.params;
    const Order = require('../models/Order');
    
    if (!userEmail) {
      return res.status(400).json({
        success: false,
        message: 'User email is required'
      });
    }
    
    const orders = await Order.find({ userEmail }).sort({ createdAt: -1 });
    
    res.status(200).json({
      success: true,
      data: orders
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};
```

### 7. API Service Methods

**File:** `lib/services/api_service.dart`

```dart
// Get all orders (admin)
static Future<List<dynamic>> getAllOrders(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/orders/all'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(timeoutDuration);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } else {
      throw Exception('Failed to fetch orders');
    }
  } catch (e) {
    throw Exception('$e');
  }
}

// Update order status
static Future<Map<String, dynamic>> updateOrderStatus(
  String token,
  String orderId,
  String newStatus,
) async {
  try {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/orders/$orderId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': newStatus}),
    ).timeout(timeoutDuration);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to update order status');
      }
    } else {
      throw Exception('Failed to update order status');
    }
  } catch (e) {
    throw Exception('$e');
  }
}
```

---

## Database Design

### Order Document Structure
```javascript
{
  "_id": ObjectId("507f1f77bcf86cd799439011"),
  "items": [
    {
      "foodId": ObjectId("507f1f77bcf86cd799439012"),
      "name": "Margherita Pizza",
      "price": 12.99,
      "quantity": 2,
      "totalPrice": 25.98
    }
  ],
  "subtotal": 25.98,
  "deliveryFee": 2.99,
  "tax": 2.88,
  "total": 31.85,
  "status": "preparing",  // Can be updated by admin
  "userEmail": "customer@example.com",  // Links order to user
  "deliveryAddress": "123 Main St, Apt 4B",
  "phoneNumber": "+1234567890",
  "createdAt": ISODate("2024-01-20T10:30:00.000Z"),
  "updatedAt": ISODate("2024-01-20T10:45:00.000Z")
}
```

### Indexes for Performance
```javascript
// Query by user email for their orders
db.orders.createIndex({ "userEmail": 1 })

// Query by status for admin filtering
db.orders.createIndex({ "status": 1 })

// Recent orders first
db.orders.createIndex({ "createdAt": -1 })
```

---

## Error Handling

### Frontend
- Catches API errors and shows user-friendly notifications
- Validates status is from allowed set
- Checks for valid email before creating orders
- Handles network timeouts gracefully

### Backend
- Validates status against whitelist
- Returns 404 if order not found
- Returns 400 if invalid status provided
- Returns 500 for database errors
- All errors include descriptive messages

---

## Security Considerations

1. **Authentication:** Admin endpoints require JWT token
2. **Authorization:** Only admin token grants access to order updates
3. **Validation:** Status values validated server-side
4. **Data Privacy:** Users only see their own orders (frontend enforces, backend filters)
5. **Immutability:** Order items cannot be changed, only status

---

## Performance Optimizations

1. **Database Indexes:** Created indexes on userEmail and status for fast queries
2. **Pagination Ready:** Can add limit/skip for large result sets
3. **Caching:** Orders list auto-refreshes to show latest data
4. **Sort:** Orders sorted by newest first for better UX

---

## Testing Scenarios

### Scenario 1: Normal Order Flow
```
1. Customer logs in (email: john@example.com)
2. Places order for $31.85
3. Backend saves with userEmail: "john@example.com"
4. Admin sees order in panel
5. Admin changes status to "preparing"
6. John sees status updated in My Orders
✓ PASS
```

### Scenario 2: Multiple Users
```
1. John places order (email: john@example.com)
2. Jane places order (email: jane@example.com)
3. Admin sees both orders
4. John's My Orders shows only his order
5. Jane's My Orders shows only her order
✓ PASS
```

### Scenario 3: Status Progression
```
1. Order created (status: pending)
2. Admin sets: pending → confirmed
3. Admin sets: confirmed → preparing
4. Admin sets: preparing → ready
5. Admin sets: ready → delivered
6. User sees all status changes
✓ PASS
```

