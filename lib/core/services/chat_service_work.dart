import 'package:chat_app/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class ChatServiceWork {
  final _fire = FirebaseFirestore.instance;

  CollectionReference get _chatRoomswork =>
      _fire.collection("chatRoomswork"); // ✅ DIFFERENT collection

  CollectionReference get _userswork =>
      _fire.collection("userswork"); // ✅ DIFFERENT users

  Future<void> saveMessage(
      Map<String, dynamic> message, String chatRoomId) {
    return _chatRoomswork
        .doc(chatRoomId)
        .collection("messages")
        .add(message);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatRoomId) {
    return _chatRoomswork
        .doc(chatRoomId)
        .collection("messages")
        .orderBy("timestamp")
        .snapshots();
  }

  Future<void> updateLastMessage(
      String currentUid,
      String receiverUid,
      String message,
      int timestamp,
  ) async {
    await _userswork.doc(currentUid).set({
  "lastMessage": {
    "content": message,
    "timestamp": timestamp,
    "senderId": currentUid,
  },
  "unreadCounter": FieldValue.increment(1),
}, SetOptions(merge: true));

await _userswork.doc(receiverUid).set({
  "lastMessage": {
    "content": message,
    "timestamp": timestamp,
    "senderId": currentUid,
  },
  "unreadCounter": 0,
}, SetOptions(merge: true));
  }
}
