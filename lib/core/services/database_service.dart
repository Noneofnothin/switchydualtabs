import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class DatabaseService {
  final FirebaseFirestore _fire;

  // Default constructor
  DatabaseService({FirebaseFirestore? fire}) : _fire = fire ?? FirebaseFirestore.instance;

  // Named factory for a specific Firebase app
  factory DatabaseService.forApp(FirebaseApp app) {
    return DatabaseService(fire: FirebaseFirestore.instanceFor(app: app));
  }

  /// Save user in default users collection
  Future<void> saveUser(Map<String, dynamic> userData) async {
    try {
      await _fire.collection("users").doc(userData["uid"]).set(userData);
    } catch (e) {
      rethrow;
    }
  }

  /// Save user in work users collection
  Future<void> saveUserWork(Map<String, dynamic> userData) async {
  await _fire
      .collection("userswork")
      .doc(userData["uid"])
      .set({
        ...userData,
        "lastMessage": null,
        "unreadCounter": 0,
      }, SetOptions(merge: true));
}


  /// Load user by uid from default collection
  Future<Map<String, dynamic>?> loadUser(String uid) async {
    try {
      final res = await _fire.collection("users").doc(uid).get();
      return res.data();
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch all users except current user
  Future<List<Map<String, dynamic>>?> fetchUsers(String currentUserId) async {
    try {
      final res = await _fire
          .collection("users")
          .where("uid", isNotEqualTo: currentUserId)
          .get();
      return res.docs.map((e) => e.data()).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Stream of users for real-time updates
  Stream<QuerySnapshot<Map<String, dynamic>>> fetchUserStream(String currentUserId) =>
      _fire
          .collection("users")
          .where("uid", isNotEqualTo: currentUserId)
          .snapshots();
}
