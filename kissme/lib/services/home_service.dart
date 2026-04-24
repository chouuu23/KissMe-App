import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class HomeService {
  static const String baseUrl = "http://127.0.0.1:8000/api";

  //////////////////////////////////////////////////////////////
  /// GET AUTH HEADER
  //////////////////////////////////////////////////////////////
  static Future<Map<String, String>> _getAuthHeaders() async {
    final token = await AuthService.getAccessToken();

    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  //////////////////////////////////////////////////////////////
  /// GET PROFILE (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<Map<String, dynamic>> getProfile() async {
    final headers = await _getAuthHeaders();

    var response = await http.get(
      Uri.parse("$baseUrl/profile/"),
      headers: headers,
    );

    if (response.statusCode == 401) {
      final refreshedToken = await AuthService.refreshAccessToken();
      response = await http.get(
        Uri.parse("$baseUrl/profile/"),
        headers: {
          "Authorization": "Bearer $refreshedToken",
          "Content-Type": "application/json",
        },
      );
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load profile");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET BANNERS
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getBanners() async {
    final response = await http.get(Uri.parse("$baseUrl/banners/"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load banners");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET CATEGORIES
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/categories/"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load categories");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET PRODUCTS
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getProducts({int? categoryId}) async {
    Uri url;

    if (categoryId == null) {
      url = Uri.parse("$baseUrl/products/");
    } else {
      url = Uri.parse("$baseUrl/products/?category=$categoryId");
    }

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load products");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET PRODUCT DETAIL
  //////////////////////////////////////////////////////////////
  static Future<Map<String, dynamic>> getProductDetail(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/products/$id/"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load product detail");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET ADDRESSES (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getAddresses() async {
    final headers = await _getAuthHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/addresses/"),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load addresses");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET CART (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getCart() async {
    final headers = await _getAuthHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/cart/"),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load cart");
    }
  }

  //////////////////////////////////////////////////////////////
  /// ADD TO CART (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<void> addToCart(int productId, int quantity) async {
    final headers = await _getAuthHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/cart/"),
      headers: headers,
      body: jsonEncode({"product": productId, "quantity": quantity}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to add product to cart");
    }
  }

  //////////////////////////////////////////////////////////////
  /// UPDATE CART QUANTITY
  //////////////////////////////////////////////////////////////
  static Future<void> updateCart(int cartId, int quantity) async {
    final headers = await _getAuthHeaders();

    final response = await http.patch(
      Uri.parse("$baseUrl/cart/$cartId/"),
      headers: headers,
      body: jsonEncode({"quantity": quantity}),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update cart");
    }
  }

  //////////////////////////////////////////////////////////////
  /// DELETE CART ITEM
  //////////////////////////////////////////////////////////////
  static Future<void> removeCart(int cartId) async {
    final headers = await _getAuthHeaders();

    final response = await http.delete(
      Uri.parse("$baseUrl/cart/$cartId/"),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Failed to delete cart item");
    }
  }

  //////////////////////////////////////////////////////////////
  /// GET FAVORITES (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<List<dynamic>> getFavorites() async {
    final headers = await _getAuthHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/favorites/"),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load favorites");
    }
  }

  //////////////////////////////////////////////////////////////
  /// ADD FAVORITE (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<Map<String, dynamic>> addFavorite(int productId) async {
    final headers = await _getAuthHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/favorites/"),
      headers: headers,
      body: jsonEncode({"product": productId}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to add favorite");
    }
  }

  //////////////////////////////////////////////////////////////
  /// REMOVE FAVORITE (JWT REQUIRED)
  //////////////////////////////////////////////////////////////
  static Future<void> removeFavorite(int favoriteId) async {
    final headers = await _getAuthHeaders();

    final response = await http.delete(
      Uri.parse("$baseUrl/favorites/$favoriteId/"),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Failed to remove favorite");
    }
  }
}
