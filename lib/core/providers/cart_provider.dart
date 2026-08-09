import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final Map<String, dynamic>? extraData;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.extraData,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
        'extra_data': extraData,
      };
}

class CartProvider extends ChangeNotifier {
  String? _serviceType; // 'lab', 'pharmacy', 'nursing'
  final List<CartItem> _items = [];
  double _extraFee = 0.0;
  
  // Patient details stored temporarily during checkout
  Map<String, dynamic>? _patientDetails;
  
  String? get serviceType => _serviceType;
  List<CartItem> get items => _items;
  double get extraFee => _extraFee;
  Map<String, dynamic>? get patientDetails => _patientDetails;

  double get subtotal {
    return _items.fold(0, (total, item) => total + (item.price * item.quantity));
  }

  double get total => subtotal + _extraFee;

  void setServiceType(String type, {double extraFee = 0.0}) {
    _serviceType = type;
    _extraFee = extraFee;
    notifyListeners();
  }

  void addItem(CartItem item) {
    // If the item already exists, increase quantity
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index >= 0) {
      _items[index] = CartItem(
        id: item.id,
        name: item.name,
        price: item.price,
        quantity: _items[index].quantity + item.quantity,
        extraData: item.extraData,
      );
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  /// Sets an exact quantity, which is what the cart's stepper needs —
  /// [addItem] can only ever increase it. A quantity of zero drops the line.
  void setQuantity(String id, int quantity) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index < 0) return;

    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      final item = _items[index];
      _items[index] = CartItem(
        id: item.id,
        name: item.name,
        price: item.price,
        quantity: quantity,
        extraData: item.extraData,
      );
    }
    notifyListeners();
  }

  int quantityOf(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    return index < 0 ? 0 : _items[index].quantity;
  }

  void setPatientDetails(Map<String, dynamic> details) {
    _patientDetails = details;
    notifyListeners();
  }

  void clearCart() {
    _serviceType = null;
    _items.clear();
    _extraFee = 0.0;
    _patientDetails = null;
    notifyListeners();
  }
}
