import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../model/user_identity_model.dart';
import '../model/message_model.dart';

class ChatScreen extends StatefulWidget {
  final String roomId;
  final UserIdentity identity;

  const ChatScreen({super.key, required this.roomId, required this.identity});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<DocumentSnapshot> _messages = [];

  bool _isLoading = false;

  bool _hasMore = true;

  DocumentSnapshot? _lastDocument;

  final int _limit = 20;

  final FirestoreService firestore = FirestoreService();

  @override
  void initState() {
    super.initState();

    _loadMessages();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreMessages();
      }
    });
  }

  Future<void> _loadMessages() async {
    final query = await FirebaseFirestore.instance
        .collection("rooms")
        .doc(widget.roomId)
        .collection("messages")
        .orderBy("timestamp", descending: true)
        .limit(_limit)
        .get();

    _messages = query.docs;

    if (_messages.isNotEmpty) {
      _lastDocument = _messages.last;
    }

    setState(() {});
  }

  Future<void> _loadMoreMessages() async {
    if (!_hasMore || _isLoading) return;

    _isLoading = true;

    final query = await FirebaseFirestore.instance
        .collection("rooms")
        .doc(widget.roomId)
        .collection("messages")
        .orderBy("timestamp", descending: true)
        .startAfterDocument(_lastDocument!)
        .limit(_limit)
        .get();

    if (query.docs.isEmpty) {
      _hasMore = false;
    } else {
      _lastDocument = query.docs.last;

      _messages.addAll(query.docs);
    }

    _isLoading = false;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Column(
          children: [
            Text("Room #${widget.roomId}", style: AppTextStyles.roomTitle),

            const SizedBox(height: 2),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore
                  .instance
                  .collection("rooms")
                  .doc(widget.roomId)
                  .collection("members")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text(
                    "0 members",
                    style: AppTextStyles.subtitle,
                  );
                }

                final count =
                    snapshot.data!.docs.length;

                return Text(
                  "$count members",
                  style: AppTextStyles.subtitle,
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("rooms")
                  .doc(widget.roomId)
                  .collection("messages")
                  .orderBy("timestamp", descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final streamMessages = snapshot.data!.docs;
                if (streamMessages.isNotEmpty) {
                  _messages = streamMessages;

                  _lastDocument = _messages.last;
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: _messages.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      if (_isLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      return const SizedBox();
                    }
                    if (_messages.isEmpty) {
                      return const Center(
                        child: Text(
                          "No messages yet",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    final message = MessageModel.fromFirestore(
                      _messages[index],
                    );

                    final previousMessage = index < _messages.length - 1
                        ? MessageModel.fromFirestore(_messages[index + 1])
                        : null;

                    final isMe = message.senderId == widget.identity.id;

                    final showDate =
                        message.timestamp != null &&
                        DateHelper.isNewDay(
                          message.timestamp!,
                          previousMessage?.timestamp,
                        );

                    return Column(
                      children: [
                        if (showDate)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.dateChip,
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              DateHelper.formatDate(
                                  message.timestamp!),
                              style: AppTextStyles.date,
                            ),
                          ),

                        Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppColors.messageMine
                                  : AppColors.messageOther,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              message.text,
                              style: TextStyle(
                                color: isMe ? Colors.black : Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: "Type message...",
                    ),
                  ),
                ),

                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: IconButton(
                    icon:  const Icon(
                      Icons.send,
                      color: Colors.black,
                    ),
                    onPressed: () async {
                      final text = _messageController.text.trim();

                      if (text.isEmpty) return;

                      await firestore.sendMessage(
                        roomId: widget.roomId,
                        text: text,
                        senderId: widget.identity.id,
                        senderName: widget.identity.name,
                      );

                      _messageController.clear();
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
