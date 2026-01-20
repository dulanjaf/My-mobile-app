const FoodItem = require('../models/FoodItem');

// Get all food items
exports.getAllFoodItems = async (req, res) => {
  try {
    const foods = await FoodItem.find();
    res.status(200).json({
      success: true,
      data: foods,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Get food items by category
exports.getFoodByCategory = async (req, res) => {
  try {
    const { category } = req.params;
    const foods = await FoodItem.find({ category });
    res.status(200).json({
      success: true,
      data: foods,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Get single food item
exports.getFoodById = async (req, res) => {
  try {
    const food = await FoodItem.findById(req.params.id);
    if (!food) {
      return res.status(404).json({
        success: false,
        message: 'Food item not found',
      });
    }
    res.status(200).json({
      success: true,
      data: food,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Create food item (Admin)
exports.createFoodItem = async (req, res) => {
  try {
    const { name, description, price, category, rating } = req.body;

    // Validation
    if (!name || !description || !price || !category) {
      return res.status(400).json({
        success: false,
        message: 'Please provide all required fields: name, description, price, category',
      });
    }

    // Validate category
    const validCategories = ['Pizza', 'Burger', 'Chinese', 'Dessert'];
    if (!validCategories.includes(category)) {
      return res.status(400).json({
        success: false,
        message: `Invalid category. Valid options: ${validCategories.join(', ')}`,
      });
    }

    // Validate price
    if (isNaN(price) || price < 0) {
      return res.status(400).json({
        success: false,
        message: 'Price must be a positive number',
      });
    }

    const foodItem = new FoodItem({
      name: name.trim(),
      description: description.trim(),
      price: parseFloat(price),
      category,
      rating: rating ? parseFloat(rating) : 4.5,
      imagePath: req.file ? `/uploads/${req.file.filename}` : null,
      image: req.file ? `/uploads/${req.file.filename}` : null,
      available: true,
    });

    const savedItem = await foodItem.save();
    res.status(201).json({
      success: true,
      message: 'Food item created successfully',
      data: savedItem,
    });
  } catch (error) {
    console.error('Error creating food item:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Error creating food item',
    });
  }
};

// Update food item (Admin)
exports.updateFoodItem = async (req, res) => {
  try {
    const { name, description, price, category, rating, available } = req.body;

    // Validate category if provided
    if (category) {
      const validCategories = ['Pizza', 'Burger', 'Chinese', 'Dessert'];
      if (!validCategories.includes(category)) {
        return res.status(400).json({
          success: false,
          message: `Invalid category. Valid options: ${validCategories.join(', ')}`,
        });
      }
    }

    // Validate price if provided
    if (price !== undefined && (isNaN(price) || price < 0)) {
      return res.status(400).json({
        success: false,
        message: 'Price must be a positive number',
      });
    }

    const updateData = {};
    if (name) updateData.name = name.trim();
    if (description) updateData.description = description.trim();
    if (price !== undefined) updateData.price = parseFloat(price);
    if (category) updateData.category = category;
    if (rating !== undefined) updateData.rating = parseFloat(rating);
    if (available !== undefined) updateData.available = available;
    if (req.file) {
      updateData.imagePath = `/uploads/${req.file.filename}`;
      updateData.image = `/uploads/${req.file.filename}`;
    }

    const food = await FoodItem.findByIdAndUpdate(
      req.params.id,
      updateData,
      { new: true, runValidators: true }
    );

    if (!food) {
      return res.status(404).json({
        success: false,
        message: 'Food item not found',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Food item updated successfully',
      data: food,
    });
  } catch (error) {
    console.error('Error updating food item:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Error updating food item',
    });
  }
};

// Delete food item (Admin)
exports.deleteFoodItem = async (req, res) => {
  try {
    const food = await FoodItem.findByIdAndDelete(req.params.id);

    if (!food) {
      return res.status(404).json({
        success: false,
        message: 'Food item not found',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Food item deleted successfully',
      data: food,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};
