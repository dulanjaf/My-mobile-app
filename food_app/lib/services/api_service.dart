import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:io';

class ApiService {
  // For Android Emulator: 10.0.2.2 is the host machine IP
  // For Physical Device: Use your PC IP address
  // For Windows: localhost
  static const String baseUrl = 'http://localhost:5001/api';
  static const String imageBaseUrl = 'http://localhost:5001';

  static const Duration timeoutDuration = Duration(seconds: 10);

  /// Build full image URL from image path
  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    // Clean the path
    String cleanPath = imagePath;
    if (cleanPath.startsWith('/')) {
      cleanPath = cleanPath.substring(1);
    }
    return '$imageBaseUrl/$cleanPath';
  }

  // User signup
  static Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'phone': phone ?? '',
              'address': address ?? '',
            }),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Connection timeout - Server not responding. Make sure backend is running on port 5001',
              );
            },
          );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Signup failed');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          throw Exception(
            error['message'] ??
                'Signup failed with status ${response.statusCode}',
          );
        } catch (e) {
          throw Exception(
            'Server error: ${response.statusCode} - ${response.body}',
          );
        }
      }
    } on SocketException catch (e) {
      throw Exception(
        'Network error: Cannot connect to server. Is the backend running?\nError: $e',
      );
    } catch (e) {
      throw Exception('$e');
    }
  }

  // User login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Connection timeout - Server not responding. Make sure backend is running on port 5001',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Login failed');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          throw Exception(
            error['message'] ??
                'Login failed with status ${response.statusCode}',
          );
        } catch (e) {
          throw Exception('Server error: ${response.statusCode}');
        }
      }
    } on SocketException catch (e) {
      throw Exception(
        'Network error: Cannot connect to server. Is the backend running?\nError: $e',
      );
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Admin signup
  static Future<Map<String, dynamic>> adminSignup({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/admin/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'name': name,
            }),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Connection timeout - Server not responding. Make sure backend is running on port 5001',
              );
            },
          );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Admin signup failed');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          throw Exception(error['message'] ?? 'Admin signup failed');
        } catch (e) {
          throw Exception('Server error: ${response.statusCode}');
        }
      }
    } on SocketException catch (e) {
      throw Exception(
        'Network error: Cannot connect to server. Is the backend running?\nError: $e',
      );
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Admin login
  static Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/admin/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Connection timeout - Server not responding. Make sure backend is running on port 5001',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Admin login failed');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          throw Exception(error['message'] ?? 'Admin login failed');
        } catch (e) {
          throw Exception('Server error: ${response.statusCode}');
        }
      }
    } on SocketException catch (e) {
      throw Exception(
        'Network error: Cannot connect to server. Is the backend running?\nError: $e',
      );
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Get admin dashboard stats
  static Future<Map<String, dynamic>> getAdminDashboardStats(
    String token,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/dashboard/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch dashboard stats');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch profile');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get all food items
  static Future<List<dynamic>> getFoodItems() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/foods/all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? [];
      } else {
        throw Exception('Failed to fetch food items');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Create order
  static Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double deliveryFee,
    required double tax,
    required double total,
    required String userEmail,
    required String deliveryAddress,
    required String phoneNumber,
  }) async {
    try {
      final requestBody = {
        'items': items,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'tax': tax,
        'total': total,
        'userEmail': userEmail,
        'deliveryAddress': deliveryAddress,
        'phoneNumber': phoneNumber,
      };

      debugPrint('Creating order with body: $requestBody');

      final response = await http
          .post(
            Uri.parse('$baseUrl/orders/create'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Connection timeout - please check if backend server is running',
              );
            },
          );

      debugPrint('Order response status: ${response.statusCode}');
      debugPrint('Order response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Order creation failed');
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(
            errorData['message'] ??
                'Order creation failed with status ${response.statusCode}',
          );
        } catch (e) {
          throw Exception(
            'Order creation failed with status ${response.statusCode}: ${response.body}',
          );
        }
      }
    } catch (e) {
      throw Exception('Order error: $e');
    }
  }

  // Get user orders
  static Future<List<dynamic>> getUserOrders(String userEmail) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/orders',
      ).replace(queryParameters: {'userEmail': userEmail});

      debugPrint('ApiService.getUserOrders -> GET $uri');

      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

      debugPrint(
        'ApiService.getUserOrders response: ${response.statusCode} ${response.body}',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? [];
      } else {
        String message = 'Failed to fetch orders (${response.statusCode})';
        try {
          final err = jsonDecode(response.body);
          if (err is Map && err['message'] != null) message = err['message'];
        } catch (_) {}
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Get all orders (Admin)
  static Future<List<dynamic>> getAllOrders(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/admin/orders/all'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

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

  // Get orders by status (Admin)
  static Future<List<dynamic>> getOrdersByStatus(
    String token,
    String status,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/admin/orders/status?status=$status'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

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

  // Update order status (Admin)
  static Future<Map<String, dynamic>> updateOrderStatus(
    String token,
    String orderId,
    String newStatus,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/admin/orders/$orderId/status'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'status': newStatus}),
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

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

  // Create food item (Admin) with image upload
  static Future<Map<String, dynamic>> createFoodItem({
    required String name,
    required String description,
    required double price,
    required String category,
    required String token,
    File? imageFile,
    double rating = 4.5,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/foods'));
      request.headers['Authorization'] = 'Bearer $token';

      // Add fields
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['category'] = category;
      request.fields['rating'] = rating.toString();

      // Add image file if provided
      if (imageFile != null && await imageFile.exists()) {
        final filename = imageFile.path.split('/').last;
        final extension = filename.split('.').last.toLowerCase();
        String mimeType = 'image/jpeg';

        if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'gif') {
          mimeType = 'image/gif';
        } else if (extension == 'webp') {
          mimeType = 'image/webp';
        }

        final parts = mimeType.split('/');
        request.files.add(
          http.MultipartFile(
            'image',
            imageFile.readAsBytes().asStream(),
            await imageFile.length(),
            filename: filename,
            contentType: MediaType(parts[0], parts[1]),
          ),
        );
      }

      final response = await request.send().timeout(
        timeoutDuration,
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to create food item');
        }
      } else {
        throw Exception('Failed to create food item');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Update food item (Admin) with image upload
  static Future<Map<String, dynamic>> updateFoodItem({
    required String foodId,
    required String name,
    required String description,
    required double price,
    required String category,
    required String token,
    File? imageFile,
    double rating = 4.5,
    bool available = true,
  }) async {
    try {
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/foods/$foodId'),
      );
      request.headers['Authorization'] = 'Bearer $token';

      // Add fields
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['category'] = category;
      request.fields['rating'] = rating.toString();
      request.fields['available'] = available.toString();

      // Add image file if provided
      if (imageFile != null && await imageFile.exists()) {
        final filename = imageFile.path.split('/').last;
        final extension = filename.split('.').last.toLowerCase();
        String mimeType = 'image/jpeg';

        if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'gif') {
          mimeType = 'image/gif';
        } else if (extension == 'webp') {
          mimeType = 'image/webp';
        }

        final parts = mimeType.split('/');
        request.files.add(
          http.MultipartFile(
            'image',
            imageFile.readAsBytes().asStream(),
            await imageFile.length(),
            filename: filename,
            contentType: MediaType(parts[0], parts[1]),
          ),
        );
      }

      final response = await request.send().timeout(
        timeoutDuration,
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to update food item');
        }
      } else {
        throw Exception('Failed to update food item');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  // Delete food item (Admin)
  static Future<Map<String, dynamic>> deleteFoodItem({
    required String foodId,
    required String token,
  }) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/foods/$foodId'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to delete food item');
        }
      } else {
        throw Exception('Failed to delete food item');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }
}
