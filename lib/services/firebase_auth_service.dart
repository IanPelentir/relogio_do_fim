import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart' as custom;
import 'firestore_service.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<custom.UserModel?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      // Fetch custom user data
      if (credential.user != null) {
        return await _firestoreService.getUser(credential.user!.uid);
      }
      return null;
    } catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  Future<custom.UserModel?> registerWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        // Create an empty custom user document in Firestore
        final customUser = custom.UserModel(
          uid: credential.user!.uid,
          email: credential.user!.email ?? email,
          favoriteEventIds: [],
        );
        await _firestoreService.createUser(customUser);
        return customUser;
      }
      return null;
    } catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthError(dynamic e) {
    if (e is FirebaseAuthException) {
      return e.message ?? 'Unknown authentication error occurred.';
    }
    return e.toString();
  }
}
