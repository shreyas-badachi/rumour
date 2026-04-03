import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final DateTime? timestamp;

  MessageModel({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
  });

  factory MessageModel.fromFirestore(
      DocumentSnapshot doc,
      ) {
    final data =
    doc.data() as Map<String, dynamic>;

    return MessageModel(
      id: doc.id,
      text: data["text"] ?? "",
      senderId: data["senderId"] ?? "",
      senderName: data["senderName"] ?? "",
      timestamp:
      (data["timestamp"]
      as Timestamp?)
          ?.toDate(),
    );
  }
}