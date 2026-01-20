const express = require('express');
const adminController = require('../controllers/adminController');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// Public routes
router.post('/signup', adminController.adminSignup);
router.post('/login', adminController.adminLogin);

// Protected routes
router.get('/profile', authMiddleware, adminController.getAdminProfile);
router.get('/dashboard/stats', authMiddleware, adminController.getDashboardStats);
router.get('/orders/all', authMiddleware, adminController.getAllOrders);
router.get('/orders/status', authMiddleware, adminController.getOrdersByStatus);
router.get('/orders/customer/:userEmail', authMiddleware, adminController.getOrdersByCustomer);
router.put('/orders/:orderId/status', authMiddleware, adminController.updateOrderStatus);

module.exports = router;
