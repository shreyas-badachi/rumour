import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> joinOrCreateRoom(String roomId) async {
    final roomRef =
    _firestore.collection("rooms").doc(roomId);

    final roomSnapshot = await roomRef.get();

    if (!roomSnapshot.exists) {
      await roomRef.set({
        "createdAt": FieldValue.serverTimestamp(),
      });

      print("Room created");
    } else {
      print("Room exists");
    }
  }

  Future<void> addMember({
    required String roomId,
    required String userId,
    required String name,
    required String avatar,
  }) async {
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("members")
        .doc(userId)
        .set({
      "name": name,
      "avatar": avatar,
      "joinedAt":
      FieldValue.serverTimestamp(),
    });
  }
  Future<void> sendMessage({
    required String roomId,
    required String text,
    required String senderId,
    required String senderName,
  }) async {
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("messages")
        .add({
      "text": text,
      "senderId": senderId,
      "senderName": senderName,
      "timestamp":
      FieldValue.serverTimestamp(),
    });
  }
}

