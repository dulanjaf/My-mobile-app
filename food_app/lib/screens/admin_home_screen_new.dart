import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import 'login_screen.dart';

class AdminHomeScreenNew extends StatefulWidget {
  final String token;
  final String adminEmail;

  const AdminHomeScreenNew({
    super.key,
    required this.token,
    required this.adminEmail,
  });

  @override
  State<AdminHomeScreenNew> createState() => _AdminHomeScreenNewState();
}

class _AdminHomeScreenNewState extends State<AdminHomeScreenNew> {
  int _selectedIndex = 0;
  List<dynamic> _orders = [];
  List<dynamic> _foodItems = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    setState(() => _isLoading = true);
    try {
      final ordersResponse = await ApiService.getAllOrders(widget.token);
      final foodResponse = await ApiService.getFoodItems();

      setState(() {
        _orders = ordersResponse;
        _foodItems = foodResponse;
        _isLoading = false;
      });
    } catch (e) {
      NotificationService.showError(e.toString().replaceAll('Exception: ', ''));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 200,
            color: Colors.grey[900],
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildSidebarItem(0, 'Dashboard', Icons.dashboard),
                _buildSidebarItem(1, 'Food Items', Icons.fastfood),
                _buildSidebarItem(2, 'Orders', Icons.shopping_cart),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    widget.adminEmail,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(
                    index: _selectedIndex,
                    children: [
                      _buildDashboard(),
                      _buildFoodItems(),
                      _buildOrders(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, String label, IconData icon) {
    return ListTile(
      selected: _selectedIndex == index,
      selectedTileColor: Colors.red,
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {
        setState(() => _selectedIndex = index);
        _loadData();
      },
    );
  }

  Widget _buildDashboard() {
    // Count orders by status
    final pending = _orders.where((o) => o['status'] == 'pending').length;
    final confirmed = _orders.where((o) => o['status'] == 'confirmed').length;
    final preparing = _orders.where((o) => o['status'] == 'preparing').length;
    final ready = _orders.where((o) => o['status'] == 'ready').length;
    final delivered = _orders.where((o) => o['status'] == 'delivered').length;

    // Calculate revenue
    double revenue = _orders
        .where((o) => o['status'] == 'delivered')
        .fold(0, (sum, o) => sum + (o['total'] ?? 0).toDouble());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            children: [
              _buildStatCard(
                'Total Orders',
                _orders.length.toString(),
                Colors.blue,
                Icons.shopping_cart,
              ),
              _buildStatCard(
                'Total Revenue',
                'Rs ${revenue.toStringAsFixed(2)}',
                Colors.green,
                Icons.attach_money,
              ),
              _buildStatCard(
                'Pending',
                pending.toString(),
                Colors.orange,
                Icons.pending,
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'Order Status Breakdown',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _buildStatusBadge('Pending', pending, Colors.orange),
              _buildStatusBadge('Confirmed', confirmed, Colors.blue),
              _buildStatusBadge('Preparing', preparing, Colors.purple),
              _buildStatusBadge('Ready', ready, Colors.indigo),
              _buildStatusBadge('Delivered', delivered, Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: color.withOpacity(0.1),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              status,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodItems() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Food Items',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _showAddFoodDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_foodItems.isEmpty)
            const Center(child: Text('No food items available'))
          else
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.2,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _foodItems.length,
              itemBuilder: (context, index) {
                final item = _foodItems[index];
                return _buildFoodItemCard(item);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFoodItemCard(dynamic item) {
    // Get image path from either imagePath or image field
    final imagePath = item['imagePath'] ?? item['image'] ?? '';
    final imageUrl = ApiService.getImageUrl(imagePath);
    final hasImage = imagePath.toString().isNotEmpty;

    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Container
          Container(
            width: double.infinity,
            height: 120,
            decoration: const BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: hasImage
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    cacheWidth: 400,
                    cacheHeight: 400,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          color: Colors.white,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('Image error: $error, URL: $imageUrl');
                      return Container(
                        color: Colors.orange.shade200,
                        child: const Icon(
                          Icons.fastfood,
                          size: 40,
                          color: Colors.white,
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.orange.shade200,
                    child: const Icon(
                      Icons.fastfood,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'] ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Rs ${(double.tryParse((item['price'] ?? 0).toString()) ?? 0.0).toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        item['category'] ?? 'General',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditFoodDialog(item),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteFoodItem(item['_id']),
                        tooltip: 'Delete',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFoodDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    String? selectedCategory = 'Pizza';
    File? selectedImage;
    final categories = ['Pizza', 'Burger', 'Chinese', 'Dessert'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Food Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Preview
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: selectedImage != null
                      ? Image.file(selectedImage!, fit: BoxFit.cover)
                      : const Center(
                          child: Icon(
                            Icons.image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) {
                      setDialogState(() {
                        selectedImage = File(image.path);
                      });
                    }
                  },
                  icon: const Icon(Icons.upload),
                  label: const Text('Pick Image'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Food Name'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    priceController.text.isEmpty ||
                    selectedCategory == null) {
                  NotificationService.showError('Please fill all fields');
                  return;
                }
                Navigator.pop(context);
                await _addFoodItem(
                  nameController.text,
                  descriptionController.text,
                  double.tryParse(priceController.text) ?? 0,
                  selectedCategory ?? 'Pizza',
                  selectedImage,
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditFoodDialog(dynamic item) {
    final nameController = TextEditingController(text: item['name']);
    final descriptionController = TextEditingController(
      text: item['description'],
    );
    final priceController = TextEditingController(
      text: item['price'].toString(),
    );
    String? selectedCategory = item['category'] ?? 'Pizza';
    File? selectedImage;
    final categories = ['Pizza', 'Burger', 'Chinese', 'Dessert'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Food Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Preview
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: selectedImage != null
                      ? Image.file(selectedImage!, fit: BoxFit.cover)
                      : () {
                          final imagePath =
                              item['imagePath'] ?? item['image'] ?? '';
                          final imageUrl = ApiService.getImageUrl(imagePath);
                          return imagePath.toString().isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  cacheWidth: 300,
                                  cacheHeight: 300,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Center(
                                          child: CircularProgressIndicator(
                                            value:
                                                loadingProgress
                                                        .expectedTotalBytes !=
                                                    null
                                                ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                : null,
                                            color: Colors.orange,
                                          ),
                                        );
                                      },
                                  errorBuilder: (context, error, stackTrace) {
                                    print(
                                      'Edit image error: $error, URL: $imageUrl',
                                    );
                                    return const Center(
                                      child: Icon(
                                        Icons.image,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    );
                                  },
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.image,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                );
                        }(),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) {
                      setDialogState(() {
                        selectedImage = File(image.path);
                      });
                    }
                  },
                  icon: const Icon(Icons.upload),
                  label: const Text('Pick New Image'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Food Name'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    priceController.text.isEmpty ||
                    selectedCategory == null) {
                  NotificationService.showError('Please fill all fields');
                  return;
                }
                Navigator.pop(context);
                await _updateFoodItem(
                  item['_id'],
                  nameController.text,
                  descriptionController.text,
                  double.tryParse(priceController.text) ?? 0,
                  selectedCategory ?? 'Pizza',
                  selectedImage,
                );
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addFoodItem(
    String name,
    String description,
    double price,
    String category,
    File? imageFile,
  ) async {
    try {
      final response = await ApiService.createFoodItem(
        name: name,
        description: description,
        price: price,
        category: category,
        token: widget.token,
        imageFile: imageFile,
      );

      if (response['success']) {
        NotificationService.showSuccess('Food item added successfully!');
        _loadData();
      }
    } catch (e) {
      NotificationService.showError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _updateFoodItem(
    String foodId,
    String name,
    String description,
    double price,
    String category,
    File? imageFile,
  ) async {
    try {
      final response = await ApiService.updateFoodItem(
        foodId: foodId,
        name: name,
        description: description,
        price: price,
        category: category,
        token: widget.token,
        imageFile: imageFile,
      );

      if (response['success']) {
        NotificationService.showSuccess('Food item updated successfully!');
        _loadData();
      }
    } catch (e) {
      NotificationService.showError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _deleteFoodItem(String foodId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Food Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final response = await ApiService.deleteFoodItem(
                  foodId: foodId,
                  token: widget.token,
                );

                if (response['success']) {
                  NotificationService.showSuccess(
                    'Food item deleted successfully!',
                  );
                  _loadData();
                }
              } catch (e) {
                NotificationService.showError(
                  e.toString().replaceAll('Exception: ', ''),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrders() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Orders',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          if (_orders.isEmpty)
            const Center(child: Text('No orders available'))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Order ID')),
                  DataColumn(label: Text('User Email')),
                  DataColumn(label: Text('Items')),
                  DataColumn(label: Text('Total')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Address')),
                  DataColumn(label: Text('Action')),
                ],
                rows: _orders.map((order) {
                  final orderId = order['_id'].toString().substring(0, 8);

                  // Build items display: "Name xQty, Name xQty"; truncate if long
                  String itemsText = '';
                  try {
                    final items = (order['items'] as List?) ?? [];
                    itemsText = items
                        .map(
                          (it) =>
                              '${it['name'] ?? 'Item'} x${it['quantity'] ?? 1}',
                        )
                        .join(', ');
                    if (itemsText.length > 80) {
                      itemsText = itemsText.substring(0, 77) + '...';
                    }
                  } catch (_) {
                    itemsText = 'N/A';
                  }

                  return DataRow(
                    cells: [
                      DataCell(Text(orderId)),
                      DataCell(Text(order['userEmail'] ?? 'Unknown')),
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: Text(
                            itemsText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          'Rs ${(double.tryParse((order['total'] ?? 0).toString()) ?? 0.0).toStringAsFixed(2)}',
                        ),
                      ),
                      DataCell(_buildStatusBadgeSmall(order['status'])),
                      DataCell(
                        Text(
                          order['deliveryAddress'] ?? 'N/A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DataCell(
                        PopupMenuButton(
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'pending',
                              child: Text('Pending'),
                            ),
                            const PopupMenuItem(
                              value: 'confirmed',
                              child: Text('Confirmed'),
                            ),
                            const PopupMenuItem(
                              value: 'preparing',
                              child: Text('Preparing'),
                            ),
                            const PopupMenuItem(
                              value: 'ready',
                              child: Text('Ready'),
                            ),
                            const PopupMenuItem(
                              value: 'delivered',
                              child: Text('Delivered'),
                            ),
                          ],
                          onSelected: (value) {
                            _updateOrderStatus(order['_id'], value);
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeSmall(String status) {
    Color color = Colors.grey;
    if (status == 'pending') color = Colors.orange;
    if (status == 'confirmed') color = Colors.blue;
    if (status == 'preparing') color = Colors.purple;
    if (status == 'ready') color = Colors.indigo;
    if (status == 'delivered') color = Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      final response = await ApiService.updateOrderStatus(
        widget.token,
        orderId,
        status,
      );

      if (response['success']) {
        NotificationService.showSuccess('Order status updated!');
        _loadData();
      }
    } catch (e) {
      NotificationService.showError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
