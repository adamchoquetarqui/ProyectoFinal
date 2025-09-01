import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Authentication
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Create user document in Firestore
      await _createUserDocument(result.user!);
      return result;
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  // Create user document
  Future<void> _createUserDocument(User user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
      'favorites': [],
      'watchlist': [],
    });
  }

  // Favorites Management
  Future<void> addToFavorites(String itemId, String itemType, Map<String, dynamic> itemData) async {
    if (currentUser == null) throw Exception('User not authenticated');
    
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('favorites')
        .doc('${itemType}_$itemId')
        .set({
      'itemId': itemId,
      'itemType': itemType, // 'movie' or 'tv'
      'itemData': itemData,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromFavorites(String itemId, String itemType) async {
    if (currentUser == null) throw Exception('User not authenticated');
    
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('favorites')
        .doc('${itemType}_$itemId')
        .delete();
  }

  Stream<QuerySnapshot> getFavorites() {
    if (currentUser == null) throw Exception('User not authenticated');
    
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('favorites')
        .orderBy('addedAt', descending: true)
        .snapshots();
  }

  Future<bool> isFavorite(String itemId, String itemType) async {
    if (currentUser == null) return false;
    
    DocumentSnapshot doc = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('favorites')
        .doc('${itemType}_$itemId')
        .get();
    
    return doc.exists;
  }

  // Watchlist Management
  Future<void> addToWatchlist(String itemId, String itemType, Map<String, dynamic> itemData) async {
    if (currentUser == null) throw Exception('User not authenticated');
    
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('watchlist')
        .doc('${itemType}_$itemId')
        .set({
      'itemId': itemId,
      'itemType': itemType, // 'movie' or 'tv'
      'itemData': itemData,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromWatchlist(String itemId, String itemType) async {
    if (currentUser == null) throw Exception('User not authenticated');
    
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('watchlist')
        .doc('${itemType}_$itemId')
        .delete();
  }

  Stream<QuerySnapshot> getWatchlist() {
    if (currentUser == null) throw Exception('User not authenticated');
    
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('watchlist')
        .orderBy('addedAt', descending: true)
        .snapshots();
  }

  Future<bool> isInWatchlist(String itemId, String itemType) async {
    if (currentUser == null) return false;
    
    DocumentSnapshot doc = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('watchlist')
        .doc('${itemType}_$itemId')
        .get();
    
    return doc.exists;
  }

  // Search History
  Future<void> addToSearchHistory(String query) async {
    if (currentUser == null) return;
    
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('searchHistory')
        .add({
      'query': query,
      'searchedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getSearchHistory() {
    if (currentUser == null) throw Exception('User not authenticated');
    
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('searchHistory')
        .orderBy('searchedAt', descending: true)
        .limit(10)
        .snapshots();
  }

  // Get recommendations based on favorites
  Future<List<String>> getRecommendationGenres() async {
    if (currentUser == null) return [];
    
    QuerySnapshot favorites = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('favorites')
        .get();
    
    Set<int> genreIds = {};
    
    for (var doc in favorites.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      Map<String, dynamic> itemData = data['itemData'];
      
      if (itemData['genre_ids'] != null) {
        List<dynamic> genres = itemData['genre_ids'];
        genreIds.addAll(genres.cast<int>());
      }
    }
    
    return genreIds.map((id) => id.toString()).toList();
  }
}
