const Order = require('../models/Order');

// Create order
exports.createOrder = async (req, res) => {
  try {
    const { items, subtotal, deliveryFee, tax, total, userEmail, deliveryAddress, phoneNumber } = req.body;

    console.log('Order creation request:', {
      items: items ? `${items.length} items` : 'no items',
      subtotal,
      deliveryFee,
      tax,
      total,
      userEmail,
      deliveryAddress,
      phoneNumber,
    });

    // Validation
    if (!items || !Array.isArray(items) || items.length === 0) {
      console.error('Validation error: Invalid items array');
      return res.status(400).json({
        success: false,
        message: 'Items must be a non-empty array',
      });
    }

    if (!userEmail || typeof userEmail !== 'string' || userEmail.trim() === '') {
      console.error('Validation error: Invalid userEmail');
      return res.status(400).json({
        success: false,
        message: 'Valid user email is required',
      });
    }

    if (!deliveryAddress || typeof deliveryAddress !== 'string' || deliveryAddress.trim() === '') {
      console.error('Validation error: Invalid deliveryAddress');
      return res.status(400).json({
        success: false,
        message: 'Delivery address is required',
      });
    }

    if (!phoneNumber || typeof phoneNumber !== 'string' || phoneNumber.trim() === '') {
      console.error('Validation error: Invalid phoneNumber');
      return res.status(400).json({
        success: false,
        message: 'Phone number is required',
      });
    }

    // Validate items structure
    const validItems = items.map(item => ({
      foodId: item.foodId,
      name: item.name || 'Unknown Item',
      price: Number(item.price) || 0,
      quantity: Number(item.quantity) || 1,
      totalPrice: Number(item.totalPrice) || 0,
    }));

    if (validItems.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'At least one valid item is required',
      });
    }

    const order = new Order({
      items: validItems,
      subtotal: Number(subtotal) || 0,
      deliveryFee: Number(deliveryFee) || 0,
      tax: Number(tax) || 0,
      total: Number(total) || 0,
      userEmail: userEmail.trim(),
      deliveryAddress: deliveryAddress.trim(),
      phoneNumber: phoneNumber.trim(),
      status: 'pending',
    });

    const savedOrder = await order.save();
    console.log('Order saved successfully:', savedOrder._id);

    res.status(201).json({
      success: true,
      message: 'Order created successfully',
      data: savedOrder,
    });
  } catch (error) {
    console.error('Order creation error:', error.message);
    console.error('Error stack:', error.stack);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to create order',
      error: process.env.NODE_ENV === 'development' ? error.toString() : undefined,
    });
  }
};

// Get orders (with filtering by email and status)
exports.getAllOrders = async (req, res) => {
  try {
    const { userEmail, status } = req.query;
    let query = {};

    if (userEmail) {
      query.userEmail = userEmail;
    }
    if (status) {
      query.status = status;
    }

    const orders = await Order.find(query).sort({ createdAt: -1 });
    res.status(200).json({
      success: true,
      data: orders,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Get order by ID
exports.getOrderById = async (req, res) => {
  try {
    const order = await Order.findById(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found',
      });
    }
    res.status(200).json({
      success: true,
      data: order,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Update order status (Admin)
exports.updateOrderStatus = async (req, res) => {
  try {
    const { status } = req.body;
    const order = await Order.findByIdAndUpdate(
      req.params.id,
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

// Delete order (Admin)
exports.deleteOrder = async (req, res) => {
  try {
    const order = await Order.findByIdAndDelete(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Order deleted successfully',
      data: order,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Get orders by status (Admin)
exports.getOrdersByStatus = async (req, res) => {
  try {
    const { status } = req.query;
    let query = {};
    
    if (status) {
      query = { status };
    }
    
    const orders = await Order.find(query).sort({ createdAt: -1 });
    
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
