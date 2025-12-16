import 'package:chat_app/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class ChatService {
  final FirebaseFirestore _fire;

  // Default Firebase app
  ChatService() : _fire = FirebaseFirestore.instance;

  // Secondary Firebase app (SwitclyWork)
  ChatService.forApp(FirebaseApp app)
      : _fire = FirebaseFirestore.instanceFor(app: secondApp);

  Future<void> saveMessage(
      Map<String, dynamic> message, String chatRoomId) async {
    await _fire
        .collection("chatRooms")
        .doc(chatRoomId)
        .collection("messages")
        .add(message);
  }

  Future<void> updateLastMessage(
    String currentUid,
    String receiverUid,
    String message,
    int timestamp,
  ) async {
    await _fire.collection("users").doc(currentUid).update({
      "lastMessage": {
        "content": message,
        "timestamp": timestamp,
        "senderId": currentUid,
      },
      "unreadCounter": FieldValue.increment(1),
    });

    await _fire.collection("users").doc(receiverUid).update({
      "lastMessage": {
        "content": message,
        "timestamp": timestamp,
        "senderId": currentUid,
      },
      "unreadCounter": 0,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatRoomId) {
    return _fire
        .collection("chatRooms")
        .doc(chatRoomId)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
