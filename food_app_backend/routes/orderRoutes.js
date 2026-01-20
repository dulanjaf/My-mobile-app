const express = require('express');
const orderController = require('../controllers/orderController');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// Public route
router.post('/create', orderController.createOrder);
// Public: list orders (supports ?userEmail=... and ?status=... for filtering)
router.get('/', orderController.getAllOrders);
router.get('/:id', orderController.getOrderById);

// Admin/Protected routes
router.get('/status/filter', authMiddleware, orderController.getOrdersByStatus);
router.put('/:id', authMiddleware, orderController.updateOrderStatus);
router.put('/:id/status', authMiddleware, orderController.updateOrderStatus);
router.delete('/:id', authMiddleware, orderController.deleteOrder);

module.exports = router;
