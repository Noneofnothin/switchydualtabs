import 'dart:async';

import 'package:chat_app/core/models/message_model.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/other/base_viewmodel.dart';
import 'package:chat_app/core/services/chat_service.dart';
import 'package:chat_app/core/services/chat_service_work.dart';
import 'package:flutter/material.dart';

class ChatViewmodelWork extends BaseViewmodel {
  final ChatServiceWork _chatService; // ✅ WORK ONLY
  final UserModel _currentUser;
  final UserModel _receiver;

  StreamSubscription? _subscription;

  ChatViewmodelWork(
    this._chatService,
    this._currentUser,
    this._receiver,
  ) {
    _init();
  }

  String chatRoomId = "";

  final TextEditingController _messageController = TextEditingController();
  TextEditingController get controller => _messageController;

  List<Message> _messages = [];
  List<Message> get messages => _messages;

  void _init() {
    _buildChatRoomId();

    _subscription = _chatService
        .getMessages(chatRoomId)
        .listen((snapshot) {
      _messages =
          snapshot.docs.map((e) => Message.fromMap(e.data())).toList();
      notifyListeners();
    });
  }

  void _buildChatRoomId() {
    if (_currentUser.uid.hashCode > _receiver.uid.hashCode) {
      chatRoomId = "${_currentUser.uid}_${_receiver.uid}";
    } else {
      chatRoomId = "${_receiver.uid}_${_currentUser.uid}";
    }
  }

  Future<void> saveMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      throw Exception("Please enter some text");
    }

    final now = DateTime.now();

    final message = Message(
      id: now.millisecondsSinceEpoch.toString(),
      content: text,
      senderId: _currentUser.uid,
      receiverId: _receiver.uid,
      timestamp: now,
    );

    // ✅ SAVES ONLY TO WORK CHAT
    await _chatService.saveMessage(
      message.toMap(),
      chatRoomId,
    );

    // ✅ UPDATES userwork collection ONLY
    await _chatService.updateLastMessage(
      _currentUser.uid!,
      _receiver.uid!,
      message.content!,
      now.millisecondsSinceEpoch,
    );

    _messageController.clear();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _messageController.dispose();
    super.dispose();
  }
}
