import 'package:chat_app/core/constants/colors.dart';
import 'package:chat_app/core/constants/styles.dart';
import 'package:chat_app/core/enums/enums.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/ui/screens/bottom_navigation/chats_list/chat_room/chat_room_work/chat_list_viewmodel_work.dart';
import 'package:chat_app/ui/screens/other/user_provider.dart';
import 'package:chat_app/ui/widgets/textfield_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ChatsListScreenWork extends StatelessWidget {
  final DatabaseService dbService; // ✅ Work DB injected
  const ChatsListScreenWork({super.key, required this.dbService});

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).user;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return ChangeNotifierProvider<ChatListViewmodelWork>(
      create: (context) => ChatListViewmodelWork(dbService, currentUser),
      child: Consumer<ChatListViewmodelWork>(
        builder: (context, model, _) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.sw * 0.05, vertical: 10.h),
            child: Column(
              children: [
                30.verticalSpace,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Chats_Work", style: h),
                ),
                20.verticalSpace,
                CustomTextfield(
                  isSearch: true,
                  hintText: "Search here...",
                  onChanged: model.search,
                ),
                10.verticalSpace,
                Expanded(
                  child: model.state == ViewState.loading
                      ? const Center(child: CircularProgressIndicator())
                      : model.filteredUsers.isEmpty
                          ? const Center(child: Text("No Users yet"))
                          : ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: model.filteredUsers.length,
                              separatorBuilder: (_, __) => 8.verticalSpace,
                              itemBuilder: (context, index) {
                                final user = model.filteredUsers[index];
                                return ChatTile(
                                  user: user,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    '/chatRoomWork', // ✅ Work Chat route
                                    arguments: user,
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ChatTile extends StatelessWidget {
  const ChatTile({super.key, required this.user, this.onTap});
  final UserModel user;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: grey.withOpacity(0.12),
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      leading: user.imageUrl == null
          ? CircleAvatar(
              backgroundColor: grey.withOpacity(0.5),
              radius: 25,
              child: Text(user.name![0], style: h),
            )
          : ClipOval(
              child: Image.network(
                user.imageUrl!,
                height: 50,
                width: 50,
                fit: BoxFit.fill,
              ),
            ),
      title: Text(user.name!),
      subtitle: Text(
        user.lastMessage != null ? user.lastMessage!["content"] : "",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            user.lastMessage == null ? "" : getTime(user),
            style: const TextStyle(color: grey),
          ),
          8.verticalSpace,
          user.unreadCounter == null || user.unreadCounter == 0
              ? const SizedBox(height: 15)
              : CircleAvatar(
                  radius: 9.r,
                  backgroundColor: primary,
                  child: Text(
                    "${user.unreadCounter}",
                    style: small.copyWith(color: Colors.white),
                  ),
                ),
        ],
      ),
    );
  }

  String getTime(UserModel user) {
    if (user.lastMessage == null) return "";
    final lastMessageTime =
        DateTime.fromMillisecondsSinceEpoch(user.lastMessage!["timestamp"]);
    final diff = DateTime.now().difference(lastMessageTime);

    if (diff.inMinutes < 60) return "${diff.inMinutes} minutes ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    return "${diff.inDays} days ago";
  }
}
