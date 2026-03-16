import 'package:flutter/material.dart';
import '../models/live_score_model.dart';
import '../services/api_service.dart';
import '../services/error_handler.dart';

class LiveScoreProvider extends ChangeNotifier {
  final APIService _apiService = APIService();

  List<LiveMatch> _liveMatches = [];
  List<LiveMatch> _searchResults = [];
  MatchDetail? _selectedMatchDetail;

  bool _isLoading = false;
  bool _isSearching = false;
  bool _isLoadingDetails = false;
  String? _error;
  String _searchQuery = '';

  // Getters
  List<LiveMatch> get liveMatches => _liveMatches;
  List<LiveMatch> get searchResults =>
      _searchQuery.isEmpty ? _liveMatches : _searchResults;
  MatchDetail? get selectedMatchDetail => _selectedMatchDetail;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  // Fetch live scores for all sports
  Future<void> fetchLiveScores() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _liveMatches = await _apiService.fetchLiveScores();
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Fetch live scores for specific sport
  Future<void> fetchLiveScoresBySport(String sport) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _liveMatches = await _apiService.fetchLiveScoresBySport(sport);
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Search matches by team, league, or sport
  Future<void> searchMatches(String query) async {
    _searchQuery = query;

    if (query.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = _liveMatches.where((match) {
        final titleLower = match.title.toLowerCase();
        final team1Lower = match.team1.toLowerCase();
        final team2Lower = match.team2.toLowerCase();
        final leagueLower = match.league.toLowerCase();
        final queryLower = query.toLowerCase();

        return titleLower.contains(queryLower) ||
            team1Lower.contains(queryLower) ||
            team2Lower.contains(queryLower) ||
            leagueLower.contains(queryLower);
      }).toList();

      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _isSearching = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _isSearching = false;
    notifyListeners();
  }

  // Fetch detailed match information
  Future<void> fetchMatchDetail(String matchId) async {
    _isLoadingDetails = true;
    _error = null;
    notifyListeners();

    try {
      _selectedMatchDetail = await _apiService.fetchMatchDetail(matchId);
      _isLoadingDetails = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoadingDetails = false;
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Refresh match details
  Future<void> refreshMatchDetail(String matchId) async {
    await fetchMatchDetail(matchId);
  }

  // Reset provider
  void reset() {
    _liveMatches = [];
    _searchResults = [];
    _selectedMatchDetail = null;
    _isLoading = false;
    _isSearching = false;
    _isLoadingDetails = false;
    _error = null;
    _searchQuery = '';
    notifyListeners();
  }
}
