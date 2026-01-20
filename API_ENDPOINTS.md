# Food App API Endpoints

## User Authentication & Profile

### Register User
- **Endpoint:** `POST /api/users/signup`
- **Body:**
  ```json
  {
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "phone": "1234567890",
    "address": "123 Main St"
  }
  ```
- **Response:** Returns user object with JWT token

### Login User
- **Endpoint:** `POST /api/users/login`
- **Body:**
  ```json
  {
    "email": "john@example.com",
    "password": "password123"
  }
  ```
- **Response:** Returns user object with JWT token

### Get User Profile
- **Endpoint:** `GET /api/users/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** Returns user profile without password

### Update User Profile
- **Endpoint:** `PUT /api/users/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
  ```json
  {
    "name": "Jane Doe",
    "phone": "0987654321",
    "address": "456 Oak Ave"
  }
  ```
- **Response:** Returns updated user profile

---

## Admin Authentication & Functions

### Admin Signup
- **Endpoint:** `POST /api/admin/signup`
- **Body:**
  ```json
  {
    "email": "admin@example.com",
    "password": "adminpass123",
    "name": "Admin User"
  }
  ```
- **Response:** Returns admin object with JWT token

### Admin Login
- **Endpoint:** `POST /api/admin/login`
- **Body:**
  ```json
  {
    "email": "admin@example.com",
    "password": "adminpass123"
  }
  ```
- **Response:** Returns admin object with JWT token

### Get Admin Profile
- **Endpoint:** `GET /api/admin/profile`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** Returns admin profile

### Get Dashboard Statistics
- **Endpoint:** `GET /api/admin/dashboard/stats`
- **Headers:** `Authorization: Bearer <token>`
- **Response:**
  ```json
  {
    "success": true,
    "data": {
      "totalOrders": 25,
      "totalRevenue": 5250.50,
      "pendingOrders": 3,
      "ordersByStatus": {
        "pending": 3,
        "confirmed": 5,
        "preparing": 2,
        "ready": 10,
        "delivered": 5
      }
    }
  }
  ```

### Get Orders by Status (Admin)
- **Endpoint:** `GET /api/admin/orders/status?status=pending`
- **Headers:** `Authorization: Bearer <token>`
- **Query Parameters:** `status` (optional) - pending, confirmed, preparing, ready, delivered
- **Response:** Returns array of orders filtered by status

---

## Orders

### Create Order
- **Endpoint:** `POST /api/orders/create`
- **Body:**
  ```json
  {
    "items": [
      {
        "foodId": "60d5ec49c1234567890abcde",
        "name": "Pizza",
        "price": 12.99,
        "quantity": 2,
        "totalPrice": 25.98
      }
    ],
    "subtotal": 25.98,
    "deliveryFee": 2.99,
    "tax": 2.34,
    "total": 31.31,
    "userEmail": "john@example.com",
    "deliveryAddress": "123 Main St",
    "phoneNumber": "1234567890"
  }
  ```
- **Response:** Returns created order object

### Get Order by ID
- **Endpoint:** `GET /api/orders/:id`
- **Response:** Returns single order object

### Get All Orders (Admin)
- **Endpoint:** `GET /api/orders`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** Returns array of all orders sorted by newest first

### Get Orders by Status Filter (Admin)
- **Endpoint:** `GET /api/orders/status/filter?status=pending`
- **Headers:** `Authorization: Bearer <token>`
- **Query Parameters:** `status` (optional) - filter by order status
- **Response:** Returns array of orders matching the status

### Update Order Status (Admin)
- **Endpoint:** `PUT /api/orders/:id`
- **Headers:** `Authorization: Bearer <token>`
- **Body:**
  ```json
  {
    "status": "preparing"
  }
  ```
- **Valid Statuses:** pending, confirmed, preparing, ready, delivered
- **Response:** Returns updated order object

### Delete Order (Admin)
- **Endpoint:** `DELETE /api/orders/:id`
- **Headers:** `Authorization: Bearer <token>`
- **Response:** Returns deleted order object

---

## Key Features Added

✅ **Fixed Authentication:** Corrected JWT token handling in admin functions
✅ **Admin Dashboard:** Get total orders, revenue, pending orders, and status breakdown
✅ **Order Status Tracking:** Filter and manage orders by status (pending, confirmed, preparing, ready, delivered)
✅ **Admin Functions:** Dedicated endpoints for admin operations
✅ **Simple Implementation:** Clean, straightforward API with proper error handling

## Usage Notes

1. All protected endpoints require JWT token in Authorization header: `Bearer <token>`
2. Tokens are returned from login/signup endpoints and valid for 7 days
3. Password hashing is handled automatically using bcrypt
4. All dates are returned in ISO format with UTC timezone
5. Order statuses flow: pending → confirmed → preparing → ready → delivered
