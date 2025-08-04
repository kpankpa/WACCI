import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firebase instances
  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;
  FirebaseStorage get storage => FirebaseStorage.instance;

  // Collections
  CollectionReference get users => firestore.collection('users');
  CollectionReference get products => firestore.collection('products');
  CollectionReference get orders => firestore.collection('orders');
  CollectionReference get categories => firestore.collection('categories');
  CollectionReference get reviews => firestore.collection('reviews');

  // Initialize Firebase
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      // Firebase initialized successfully
    } catch (e) {
      // Firebase initialization error
      rethrow;
    }
  }

  // Get current user
  User? get currentUser => auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Get current user ID
  String? get currentUserId => currentUser?.uid;

  // Auth state changes stream
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // User data stream
  Stream<DocumentSnapshot>? get currentUserStream {
    if (currentUserId == null) return null;
    return users.doc(currentUserId).snapshots();
  }
}
