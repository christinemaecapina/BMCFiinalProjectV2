import 'package:flutter/material.dart';
import 'package:digitalcomicsmanga_app/models/cart_item.dart'; // Import your new model

class CartProvider with ChangeNotifier {
  // A private map to hold cart items. Key: Product ID, Value: CartItem object
  final Map<String, CartItem> _items = {};

  // Getter to provide a read-only list of items to widgets
  Map<String, CartItem> get items {
    return {..._items};
  }

  // Getter to calculate the total number of items (sum of all quantities)
  int get itemCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  // Getter to calculate the total amount of the cart
  double get totalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // --- Core Methods ---

  // 1. Adds a product or increases its quantity
  void addItem(String productId, String name, double price) {
    if (_items.containsKey(productId)) {
      // Item already in cart: increase quantity
      _items.update(
        productId,
            (existingItem) => CartItem(
          id: existingItem.id,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity + 1, // <<< Increment quantity
        ),
      );
    } else {
      // New item: add to the map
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
    notifyListeners(); // Tell all listening widgets (like CartScreen) to rebuild
  }

  // 2. Removes a single item or decreases quantity
  void removeItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }

    // Check if we need to decrement or fully remove the item
    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
            (existingItem) => CartItem(
          id: existingItem.id,
          name: existingItem.name,
          price: existingItem.price,
          quantity: existingItem.quantity - 1, // <<< Decrement quantity
        ),
      );
    } else {
      // Quantity is 1, so fully remove the item
      _items.remove(productId);
    }
    notifyListeners();
  }

  // 3. Removes an entire product line from the cart
  void removeProduct(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // 4. Clears the entire cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}