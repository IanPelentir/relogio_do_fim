import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<EventModel> _allEvents = [];
  List<EventModel> _filteredEvents = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Filters
  String _searchKeyword = '';
  String _selectedCountry = 'All';

  List<EventModel> get events => _filteredEvents.isEmpty && _searchKeyword.isEmpty && _selectedCountry == 'All' ? _allEvents : _filteredEvents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get availableCountries {
    final Set<String> countries = {'All'};
    for (var event in _allEvents) {
      if (event.country.isNotEmpty && event.country != 'Global') {
        countries.add(event.country);
      }
    }
    return countries.toList()..sort();
  }

  Future<void> fetchEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allEvents = await _apiService.fetchEvents(limit: 100);
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setKeywordFilter(String keyword) {
    _searchKeyword = keyword.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  void setCountryFilter(String country) {
    _selectedCountry = country;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredEvents = _allEvents.where((event) {
      final matchesKeyword = _searchKeyword.isEmpty ||
          event.title.toLowerCase().contains(_searchKeyword) ||
          event.description.toLowerCase().contains(_searchKeyword);
      
      final matchesCountry = _selectedCountry == 'All' || event.country == _selectedCountry;

      return matchesKeyword && matchesCountry;
    }).toList();
  }
  
  EventModel? getEventById(String id) {
    try {
      return _allEvents.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
