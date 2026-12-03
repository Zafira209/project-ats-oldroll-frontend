
import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.harga * quantity;
}

class CartService {
  static final ValueNotifier<List<CartItem>> items =
      ValueNotifier<List<CartItem>>([]);

  static void addToCart(Product product) {
    final currentItems = [...items.value];

    final index = currentItems.indexWhere(
      (item) => item.product.idProduct == product.idProduct,
    );

    if (index != -1) {
      if (currentItems[index].quantity < product.stok) {
        currentItems[index].quantity++;
      }
    } else {
      if (product.stok > 0) {
        currentItems.add(
          CartItem(product: product),
        );
      }
    }

    items.value = currentItems;
  }

  static void increaseQuantity(CartItem item) {
    final currentItems = [...items.value];

    final index = currentItems.indexOf(item);

    if (index != -1 &&
        currentItems[index].quantity < item.product.stok) {
      currentItems[index].quantity++;
    }

    items.value = currentItems;
  }

  static void decreaseQuantity(CartItem item) {
    final currentItems = [...items.value];

    final index = currentItems.indexOf(item);

    if (index == -1) return;

    if (currentItems[index].quantity > 1) {
      currentItems[index].quantity--;
    } else {
      currentItems.removeAt(index);
    }

    items.value = currentItems;
  }

  static void removeItem(CartItem item) {
    final currentItems = [...items.value];

    currentItems.remove(item);

    items.value = currentItems;
  }

  static double get total {
    return items.value.fold(
      0,
      (sum, item) => sum + item.subtotal,
    );
  }

  static void clearCart() {
    items.value = [];
  }
}
