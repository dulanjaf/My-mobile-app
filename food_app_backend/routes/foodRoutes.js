const express = require('express');
const foodController = require('../controllers/foodController');
const upload = require('../middleware/upload');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// Public routes
router.get('/all', foodController.getAllFoodItems);
router.get('/category/:category', foodController.getFoodByCategory);
router.get('/:id', foodController.getFoodById);

// Admin routes
router.post('/', authMiddleware, upload.single('image'), foodController.createFoodItem);
router.put('/:id', authMiddleware, upload.single('image'), foodController.updateFoodItem);
router.delete('/:id', authMiddleware, foodController.deleteFoodItem);

module.exports = router;
