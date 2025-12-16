import 'dart:developer';

import 'package:chat_app/core/enums/enums.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/other/base_viewmodel.dart';
import 'package:chat_app/core/services/database_service.dart';

class ChatListViewmodelWork extends BaseViewmodel {
  final DatabaseService _db;
  final UserModel _currentUser;

  ChatListViewmodelWork(this._db, this._currentUser) {
    fetchUsers();
  }

  List<UserModel> _users = [];
  List<UserModel> _filteredUsers = [];

  List<UserModel> get users => _users;
  List<UserModel> get filteredUsers => _filteredUsers;

  void search(String value) {
    _filteredUsers = _users
        .where(
          (e) => e.name!
              .toLowerCase()
              .contains(value.toLowerCase()),
        )
        .toList();
    notifyListeners();
  }

  void fetchUsers() async {
    try {
      setstate(ViewState.loading);

      _db.fetchUserStream(_currentUser.uid!).listen((snapshot) {
        _users =
            snapshot.docs.map((e) => UserModel.fromMap(e.data())).toList();
        _filteredUsers = _users;
        notifyListeners();
      });

      setstate(ViewState.idle);
    } catch (e) {
      setstate(ViewState.idle);
      log("WORK CHAT – Error Fetching Users: $e");
    }
  }
}
