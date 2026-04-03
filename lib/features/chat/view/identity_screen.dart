import 'package:flutter/material.dart';

import '../model/user_identity_model.dart';
import 'chat_screen.dart';

class IdentityScreen extends StatelessWidget {
  final UserIdentity identity;
  final String roomId;

  const IdentityScreen({
    super.key,
    required this.identity,
    required this.roomId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding:
          const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Text(
                "For this room, you are",
                style: TextStyle(
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 20),

              CircleAvatar(
                radius: 40,
                backgroundImage:
                NetworkImage(
                    identity.avatar),
              ),

              const SizedBox(height: 20),

              Text(
                identity.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          roomId: roomId,
                          identity: identity,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                      "Acknowledge and continue"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}