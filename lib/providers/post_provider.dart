import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../services/error_handler.dart';

class PostProvider extends ChangeNotifier {
  final APIService _apiService = APIService();

  List<Post> _posts = [];
  List<Post> _featuredPosts = [];
  List<Post> _searchResults = [];

  int _currentPage = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSearching = false;
  String? _error;
  String? _searchError;

  // Getters
  List<Post> get posts => _posts;
  List<Post> get featuredPosts => _featuredPosts;
  List<Post> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String? get searchError => _searchError;
  int get currentPage => _currentPage;

  // Fetch initial posts
  Future<void> fetchPosts({List<int>? categories}) async {
    _isLoading = true;
    _error = null;
    _currentPage = 1;
    notifyListeners();

    try {
      _posts = await _apiService.getPosts(page: _currentPage, categories: categories);
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Load more posts (pagination)
  Future<void> loadMorePosts({List<int>? categories}) async {
    if (_isLoadingMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final newPosts = await _apiService.getPosts(page: _currentPage, categories: categories);
      _posts.addAll(newPosts);
      _isLoadingMore = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _currentPage--; // Revert page if error
      _isLoadingMore = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Fetch featured posts
  Future<void> fetchFeaturedPosts() async {
    try {
      _featuredPosts = await _apiService.getFeaturedPosts(limit: 5);
      notifyListeners();
    } catch (e) {
      // Silently fail for featured posts
    }
  }

  // Search posts
  Future<void> searchPosts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      _searchError = null;
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchPosts(query: query);
      _isSearching = false;
      _searchError = null;
      notifyListeners();
    } catch (e) {
      _isSearching = false;
      _searchError = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Clear search
  void clearSearch() {
    _searchResults = [];
    _searchError = null;
    _isSearching = false;
    notifyListeners();
  }

  // Get single post by ID
  Future<Post?> getPostById(int id) async {
    try {
      return await _apiService.getPostById(id);
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // Bookmark/Unbookmark post
  void toggleBookmark(Post post) {
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(isBookmarked: !_posts[index].isBookmarked);
      notifyListeners();
    }
  }

  // Reset provider
  void reset() {
    _posts = [];
    _featuredPosts = [];
    _searchResults = [];
    _currentPage = 1;
    _isLoading = false;
    _isLoadingMore = false;
    _isSearching = false;
    _error = null;
    _searchError = null;
    notifyListeners();
  }
}
