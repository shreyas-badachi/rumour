import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/firestore_service.dart';
import '../model/user_identity_model.dart';
import '../model/message_model.dart';

class ChatScreen extends StatefulWidget {
  final String roomId;
  final UserIdentity identity;

  const ChatScreen({
    super.key,
    required this.roomId,
    required this.identity,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends State<ChatScreen> {
  final TextEditingController
  _messageController =
  TextEditingController();

  final FirestoreService firestore =
  FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text("Room ${widget.roomId}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<
                QuerySnapshot>(
              stream: FirebaseFirestore
                  .instance
                  .collection("rooms")
                  .doc(widget.roomId)
                  .collection("messages")
                  .orderBy(
                "timestamp",
                descending: true,
              )
                  .limit(20)
                  .snapshots(),
              builder:
                  (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final messages =
                    snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  itemCount:
                  messages.length,
                  itemBuilder:
                      (context, index) {
                    final message =
                    MessageModel
                        .fromFirestore(
                        messages[
                        index]);

                    final isMe =
                        message.senderId ==
                            widget.identity.id;

                    return Align(
                      alignment: isMe
                          ? Alignment
                          .centerRight
                          : Alignment
                          .centerLeft,
                      child: Container(
                        margin:
                        const EdgeInsets
                            .all(8),
                        padding:
                        const EdgeInsets
                            .all(12),
                        decoration:
                        BoxDecoration(
                          color: isMe
                              ? Colors
                              .greenAccent
                              : Colors
                              .grey
                              .shade800,
                          borderRadius:
                          BorderRadius
                              .circular(
                              12),
                        ),
                        child: Text(
                          message.text,
                          style:
                          TextStyle(
                            color: isMe
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding:
            const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller:
                    _messageController,
                    decoration:
                    const InputDecoration(
                      hintText:
                      "Type message...",
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(
                      Icons.send),
                  onPressed: () async {
                    final text =
                    _messageController
                        .text
                        .trim();

                    if (text.isEmpty) return;

                    await firestore
                        .sendMessage(
                      roomId:
                      widget.roomId,
                      text: text,
                      senderId: widget
                          .identity.id,
                      senderName:
                      widget.identity
                          .name,
                    );

                    _messageController
                        .clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}