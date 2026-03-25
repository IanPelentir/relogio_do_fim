import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthController extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthController() {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        _listenToUserChanges(firebaseUser.uid);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  void _listenToUserChanges(String uid) {
    _firestoreService.streamUser(uid).listen((user) async {
      if (user == null) {
        // Heal missing Firestore document
        final fbUser = _authService.currentUser;
        if (fbUser != null) {
          final customUser = UserModel(
            uid: fbUser.uid,
            email: fbUser.email ?? '',
            favoriteEventIds: [],
          );
          try {
            await _firestoreService.createUser(customUser);
            _currentUser = customUser;
          } catch (e) {
            _currentUser = null;
          }
        } else {
          _currentUser = null;
        }
      } else {
        _currentUser = user;
      }
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signInWithEmailAndPassword(email, password);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.registerWithEmailAndPassword(email, password);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authService.signOut();
    _setLoading(false);
  }

  Future<void> toggleFavorite(String eventId) async {
    if (_currentUser == null) return;
    
    bool isAdding = !_currentUser!.favoriteEventIds.contains(eventId);
    await _firestoreService.toggleFavorite(_currentUser!.uid, eventId, isAdding);
  }

  bool isFavorite(String eventId) {
    return _currentUser?.favoriteEventIds.contains(eventId) ?? false;
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
