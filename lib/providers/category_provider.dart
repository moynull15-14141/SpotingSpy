import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../services/error_handler.dart';

class CategoryProvider extends ChangeNotifier {
  final APIService _apiService = APIService();

  List<Category> _categories = [];
  List<int> _selectedCategories = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Category> get categories => _categories;
  List<int> get selectedCategories => _selectedCategories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch categories
  Future<void> fetchCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _apiService.getCategories();
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Toggle category selection
  void toggleCategory(int categoryId) {
    if (_selectedCategories.contains(categoryId)) {
      _selectedCategories.remove(categoryId);
    } else {
      _selectedCategories.add(categoryId);
    }
    notifyListeners();
  }

  // Get category by ID
  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear all selections
  void clearSelection() {
    _selectedCategories = [];
    notifyListeners();
  }

  // Get selected category names
  List<String> getSelectedCategoryNames() {
    return _selectedCategories
        .map((id) => getCategoryById(id)?.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }
}
