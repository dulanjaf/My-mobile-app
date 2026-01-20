# Food App Backend

## Setup Instructions

### Prerequisites
- Node.js installed
- MongoDB Atlas account
- npm or yarn

### Installation

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file in the root directory with:
```
MONGODB_URI=mongodb+srv://admin:FHdulanja@321@foodapp.iiz2mnj.mongodb.net/admin
PORT=5000
JWT_SECRET=your_jwt_secret_key_change_this
```

3. Start the server:
```bash
npm start
```

For development with auto-reload:
```bash
npm run dev
```

The server will run on `http://localhost:5000`

## API Endpoints

### Food Items
- `GET /api/foods/all` - Get all food items
- `GET /api/foods/category/:category` - Get food by category
- `GET /api/foods/:id` - Get food by ID
- `POST /api/foods` - Create food item (Admin only)
- `PUT /api/foods/:id` - Update food item (Admin only)
- `DELETE /api/foods/:id` - Delete food item (Admin only)

### Admin Authentication
- `POST /api/admin/signup` - Create admin account
- `POST /api/admin/login` - Admin login
- `GET /api/admin/profile` - Get admin profile (Auth required)

### Orders
- `POST /api/orders/create` - Create order
- `GET /api/orders/:id` - Get order by ID
- `GET /api/orders` - Get all orders (Admin only)
- `PUT /api/orders/:id` - Update order status (Admin only)
- `DELETE /api/orders/:id` - Delete order (Admin only)

## Default Admin Credentials
- Email: `d@gmail.com`
- Password: `123`

## File Uploads
Images are uploaded via multer and stored in the `uploads/` folder.

## Database Structure
The app uses MongoDB with three main collections:
- `fooditems` - Food menu items
- `orders` - Customer orders
- `admins` - Admin users
