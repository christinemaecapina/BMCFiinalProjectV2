import 'package:flutter/foundation.dart';
import 'dart:collection';

// Simple model for an item in the cart
class CartItem {
  final String id; // Unique product ID
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
}

class CartProvider with ChangeNotifier {
  // A map to store cart items, using the product ID as the key for quick lookup
  final Map<String, CartItem> _items = {};

  // Unmodifiable view of the cart items for external access
  UnmodifiableMapView<String, CartItem> get items {
    return UnmodifiableMapView(_items);
  }

  // Total count of unique items in the cart (for the cart badge/icon)
  int get itemCount {
    return _items.length;
  }

  // Total price of all items in the cart
  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  // Method to add a product to the cart or increase its quantity
  void addItem(String productId, String name, double price) {
    if (_items.containsKey(productId)) {
      // Product already in cart: increase quantity
      _items.update(
        productId,
            (existingItem) => CartItem(
          id: existingItem.id,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity + 1, // Increment quantity
        ),
      );
    } else {
      // Product not in cart: add new item
      _items.putIfAbsent(
        productId,
            () => CartItem(
          id: productId,
          name: name,
          price: price,
          quantity: 1, // Start with 1
        ),
      );
    }

    // Notify all listeners (widgets) that the cart has changed
    notifyListeners();
  }

  // Method to remove a single unit of an item
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }

    if (_items[productId]!.quantity > 1) {
      // If quantity is more than 1, just decrement it
      _items.update(
        productId,
            (existingItem) => CartItem(
          id: existingItem.id,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity - 1,
        ),
      );
    } else {
      // If quantity is 1, remove the item entirely
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Method to remove an item entirely from the cart
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Method to clear the entire cart (e.g., after checkout)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}