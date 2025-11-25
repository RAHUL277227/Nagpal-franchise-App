import 'package:flutter/material.dart';

class ProductProvider extends ChangeNotifier {
  Map<int, int> _productCounts = {};
  List<dynamic> _products = [];

  Map<int, int> get productCounts => _productCounts;
  List<dynamic> get products => _products;

  void setProducts(List<dynamic> products) {
    _products = products;
    notifyListeners();
  }

  void addProduct(int index) {
    _productCounts[index] = (_productCounts[index] ?? 0) + 1;
    notifyListeners();
  }

  void removeProduct(int index) {
    if (_productCounts[index] != null && _productCounts[index]! > 1) {
      _productCounts[index] = _productCounts[index]! - 1;
    } else {
      _productCounts.remove(index);
    }
    notifyListeners();
  }
}
