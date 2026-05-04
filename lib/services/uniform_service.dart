import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/uniform_model.dart';
import 'auth_service.dart';

class UniformService {
  // Use your local IP (e.g., 192.168.1.5) if testing on a real device
  static const String baseUrl = "https://nirmalancc-backend.onrender.com";

  // --- 1. GET: Fetch all inventory items ---
  Future<List<UniformItem>> fetchInventory() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/officer/inventory/manage/'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((item) => UniformItem.fromJson(item)).toList();
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Could not connect to backend: $e');
    }
  }

  // --- 2. POST: Unified Save Method (Handles Create) ---
  Future<bool> saveItem({
    required String name,
    required String price,
    required String qty,
    File? imageFile,
  }) async {
    try {
      final token = await AuthService.getToken();
      var uri = Uri.parse('$baseUrl/api/officer/inventory/manage/');
      var request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = "Bearer $token";
      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['total_quantity'] = qty;
      request.fields['available_quantity'] = qty;
      request.fields['item_type'] = "UNIFORM"; // Default or dynamic

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ));
      }

      var streamedResponse = await request.send();
      return streamedResponse.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // --- 3. PATCH: Full Update (Handles Text + Optional Image) ---
  Future<bool> updateItem({
    required int id,
    required String name,
    required String price,
    required String qty,
    File? imageFile,
  }) async {
    try {
      final token = await AuthService.getToken();
      var uri = Uri.parse('$baseUrl/api/officer/inventory/manage/$id/');

      // We use Multipart even for PATCH if an image is involved
      var request = http.MultipartRequest('PATCH', uri);
      request.headers['Authorization'] = "Bearer $token";

      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['total_quantity'] = qty;
      request.fields['available_quantity'] = qty;

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ));
      }

      var streamedResponse = await request.send();
      return streamedResponse.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- 2. POST: Add new item with Image (Multipart) ---
  Future<bool> addItem({
    required String name,
    required String itemType,
    required double price,
    required int quantity,
    required File imageFile,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/api/officer/inventory/manage/');
      var request = http.MultipartRequest('POST', uri);

      // Adding text fields
      request.fields['name'] = name;
      request.fields['item_type'] = itemType;
      request.fields['price'] = price.toString();
      request.fields['total_quantity'] = quantity.toString();
      request.fields['available_quantity'] = quantity.toString();

      // Adding image file
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 201;
    } catch (e) {
      print("POST Error: $e");
      return false;
    }
  }

  // --- 3. PATCH: Update specific item details (e.g., stock adjustment) ---
  Future<bool> updateItemStock(int id, int newQuantity) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.patch(
        Uri.parse('$baseUrl/api/officer/inventory/manage/$id/'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "total_quantity": newQuantity,
          "available_quantity": newQuantity,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- 4. DELETE: Remove an item from the inventory ---
  Future<bool> deleteItem(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/officer/inventory/manage/$id/'),
      );
      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // --- 5. GET: Fetch all cadet orders for review ---
  Future<List<UniformOrder>> fetchOrders() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/officer/orders/all/'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse
            .map((order) => UniformOrder.fromJson(order))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Order Fetch Error: $e');
    }
  }

  // --- 6. PATCH: Process Order (Approve/Reject with message) ---
  Future<bool> updateOrderStatus(
      int orderId, String status, String note) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.patch(
        Uri.parse('$baseUrl/api/officer/orders/review/$orderId/'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "status": status,
          "officer_note": note, // This is the pickup/reject message
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Order Update Error: $e");
      return false;
    }
  }

  Future<List<UniformItem>> fetchAvailableStock() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/api/cadet/inventory/'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          // Add your Auth Token here if using Token Auth
          // "Authorization": "Token $token",
        },
      );

      if (response.statusCode == 200) {
        final List jsonResponse = json.decode(response.body);
        return jsonResponse.map((item) => UniformItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load stock: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  // --- 2. POST: Submit Multi-item Order (The Cart) ---
  Future<bool> placeOrder({
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
  }) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/api/cadet/order/place/'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "payment_method": paymentMethod,
          "items": cartItems, // Matches the 'items' key in your Django view
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      print("Order Placement Error: $e");
      return false;
    }
  }

  // --- 3. GET: Fetch Cadet's Virtual Bills (History) ---
  Future<List<UniformOrder>> fetchMyBills() async {
    try {
      final token = await AuthService.getToken();
      final response = await http
          .get(Uri.parse('$baseUrl/api/cadet/orders/my-bills/'), headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      });

      if (response.statusCode == 200) {
        final List jsonResponse = json.decode(response.body);
        return jsonResponse
            .map((order) => UniformOrder.fromJson(order))
            .toList();
      } else {
        throw Exception('Failed to load bills');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
}
