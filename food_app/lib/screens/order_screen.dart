import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../screens/order_confirmation_screen.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class OrderScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalAmount;
  final String? userEmail;

  const OrderScreen({
    super.key,
    required this.cartItems,
    required this.totalAmount,
    this.userEmail,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _apartmentController = TextEditingController();
  String _selectedDeliveryTime = 'ASAP';
  String _selectedPaymentMethod = 'Card';
  bool _agreeToTerms = false;
  bool _isProcessing = false;

  final List<String> deliveryTimes = [
    'ASAP',
    '30 mins',
    '1 hour',
    '2 hours',
    'Schedule for later',
  ];
  final List<String> paymentMethods = ['Card', 'Cash', 'Digital Wallet'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _apartmentController.dispose();
    super.dispose();
  }

  void _placeOrder() async {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _addressController.text.isEmpty) {
      NotificationService.showWarning('Please fill all required fields');
      return;
    }

    if (!_agreeToTerms) {
      NotificationService.showWarning('Please agree to terms and conditions');
      return;
    }

    if (widget.cartItems.isEmpty) {
      NotificationService.showWarning('Your cart is empty');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Prepare order items
      final items = widget.cartItems
          .map(
            (cartItem) => {
              'foodId': cartItem.foodItem.id.toString(),
              'name': cartItem.foodItem.name,
              'price': cartItem.foodItem.price,
              'quantity': cartItem.quantity,
              'totalPrice': cartItem.totalPrice,
            },
          )
          .toList();

      // Calculate fees
      final subtotal = widget.totalAmount;
      final deliveryFee = 2.99;
      final tax = (subtotal * 0.1); // 10% tax
      final total = subtotal + deliveryFee + tax;

      final userEmail = widget.userEmail?.trim();
      if (userEmail == null || userEmail.isEmpty) {
        NotificationService.showError(
          'User email is required. Please login again.',
        );
        setState(() => _isProcessing = false);
        return;
      }

      final deliveryAddress = _addressController.text.trim();
      final phoneNumber = _phoneController.text.trim();

      if (deliveryAddress.isEmpty || phoneNumber.isEmpty) {
        NotificationService.showError(
          'Please fill in delivery address and phone number',
        );
        setState(() => _isProcessing = false);
        return;
      }

      // Create order in database
      final response = await ApiService.createOrder(
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        tax: tax,
        total: total,
        userEmail: userEmail,
        deliveryAddress: deliveryAddress,
        phoneNumber: phoneNumber,
      );

      if (response['success']) {
        NotificationService.showSuccess('Order placed successfully!');

        if (mounted) {
          setState(() => _isProcessing = false);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => OrderConfirmationScreen(
                name: _nameController.text,
                address: _addressController.text,
                deliveryTime: _selectedDeliveryTime,
                totalAmount: total,
                itemCount: widget.cartItems.length,
              ),
            ),
          );
        }
      }
    } catch (e) {
      String errorMessage = e.toString().replaceAll('Exception: ', '');

      // Check for common error messages
      if (errorMessage.contains('Connection timeout')) {
        errorMessage =
            'Connection timeout. Please make sure the app server is running.';
      } else if (errorMessage.contains('Failed to create order')) {
        errorMessage =
            'Failed to create order. Please check your internet connection.';
      }

      NotificationService.showError(errorMessage);
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Items Summary
              const Text(
                'Order Summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: widget.cartItems.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.foodItem.name} x${item.quantity}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            'Rs ${item.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Delivery Information
              const Text(
                'Delivery Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  hintText: 'Phone Number',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  hintText: 'Street Address',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _apartmentController,
                decoration: InputDecoration(
                  hintText: 'Apartment, Suite, etc. (Optional)',
                  prefixIcon: const Icon(Icons.home_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Delivery Time
              const Text(
                'Delivery Time',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectedDeliveryTime,
                isExpanded: true,
                items: deliveryTimes.map((time) {
                  return DropdownMenuItem(value: time, child: Text(time));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedDeliveryTime = value!);
                },
                underline: Container(height: 1, color: Colors.grey.shade300),
              ),
              const SizedBox(height: 24),

              // Payment Method
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...paymentMethods.map((method) {
                return RadioListTile(
                  title: Text(method),
                  value: method,
                  groupValue: _selectedPaymentMethod,
                  onChanged: (value) {
                    setState(() => _selectedPaymentMethod = value!);
                  },
                  contentPadding: EdgeInsets.zero,
                );
              }),
              const SizedBox(height: 24),

              // Price Summary
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount'),
                        Text(
                          'Rs ${widget.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Terms & Conditions
              Row(
                children: [
                  Checkbox(
                    value: _agreeToTerms,
                    onChanged: (value) {
                      setState(() => _agreeToTerms = value!);
                    },
                  ),
                  Expanded(
                    child: Text(
                      'I agree to the terms and conditions',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Place Order Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Place Order',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
