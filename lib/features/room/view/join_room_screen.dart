import 'package:flutter/material.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/services/identity_service.dart';
import '../../chat/view/identity_screen.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final TextEditingController _roomController =
  TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.key,
                size: 80,
                color: Colors.greenAccent,
              ),

              const SizedBox(height: 40),

              const Text(
                "Join A Room",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Enter the code to join the anon chat room",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _roomController,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  letterSpacing: 10,
                  fontSize: 22,
                ),
                decoration: InputDecoration(
                  hintText: "____",
                  filled: true,
                  fillColor: Colors.grey.shade900,
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final roomId =
                    _roomController.text.trim();

                    if (roomId.isEmpty) return;

                    final firestore =
                    FirestoreService();

                    await firestore.joinOrCreateRoom(
                        roomId);

                    final identityService =
                    IdentityService();

                    final identity =
                    await identityService
                        .getIdentity(roomId);

                    if (!mounted) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            IdentityScreen(
                              identity: identity,
                              roomId: roomId,
                            ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.greenAccent,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text(
                    "Join",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}