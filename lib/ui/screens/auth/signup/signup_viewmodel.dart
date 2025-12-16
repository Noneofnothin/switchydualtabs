import 'dart:developer';
import 'dart:io';

import 'package:chat_app/core/enums/enums.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/other/base_viewmodel.dart';
import 'package:chat_app/core/services/auth_service.dart';
import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/core/services/storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class SignupViewmodel extends BaseViewmodel {
  final AuthService _auth;
  final DatabaseService _defaultDb;
  final DatabaseService _workDb;
  final StorageService _storage;

  SignupViewmodel(
    this._auth,
    this._defaultDb,
    this._workDb,
    this._storage,
  );

  final ImagePicker _picker = ImagePicker();

  String _name = "";
  String _email = "";
  String _password = "";
  String _confirmPassword = "";

  File? _image;
  File? get image => _image;

  // ---------------- IMAGE ----------------

  Future<void> pickImage() async {
    final pic = await _picker.pickImage(source: ImageSource.gallery);
    if (pic != null) {
      _image = File(pic.path);
      notifyListeners();
    }
  }

  // ---------------- FORM ----------------

  void setName(String value) {
    _name = value.trim();
  }

  void setEmail(String value) {
    _email = value.trim();
  }

  void setPassword(String value) {
    _password = value;
  }

  void setConfirmPassword(String value) {
    _confirmPassword = value;
  }

  // ---------------- SIGNUP ----------------

  Future<void> signup() async {
    setstate(ViewState.loading);

    try {
      if (_password != _confirmPassword) {
        throw Exception("Passwords do not match");
      }

      // 1️⃣ Firebase Auth
      final userCredential = await _auth.signup(_email, _password);
      final uid = userCredential?.uid;

      if (uid == null) {
        throw Exception("Signup failed");
      }

      // 2️⃣ Upload image (optional)
      String? imageUrl;
      if (_image != null) {
        imageUrl = await _storage.uploadImage(_image!);
      }

      // 3️⃣ Build user model
      final user = UserModel(
        uid: uid,
        name: _name,
        email: _email,
        imageUrl: imageUrl,
        unreadCounter: 0,
        lastMessage: null,
      );

      // 4️⃣ Save to DEFAULT database (users)
      await _defaultDb.saveUser(user.toMap());

      // 5️⃣ Save to WORK database (userswork)
      await _workDb.saveUserWork(user.toMap());

      log("✅ User created in BOTH databases");

      setstate(ViewState.idle);
    } on FirebaseAuthException catch (e) {
      setstate(ViewState.idle);
      log(e.message ?? e.code);
      rethrow;
    } catch (e) {
      setstate(ViewState.idle);
      log(e.toString());
      rethrow;
    }
  }
}
