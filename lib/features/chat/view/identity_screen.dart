import 'package:flutter/material.dart';

import '../../../core/services/firestore_service.dart';
import '../model/user_identity_model.dart';
import 'chat_screen.dart';

class IdentityScreen extends StatefulWidget {
  final UserIdentity identity;
  final String roomId;

  const IdentityScreen({
    super.key,
    required this.identity,
    required this.roomId,
  });

  @override
  State<IdentityScreen> createState() =>
      _IdentityScreenState();
}

class _IdentityScreenState
    extends State<IdentityScreen> {

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
      const Color(0xFF05060A),

      body: SafeArea(
        child: Padding(
          padding:
          const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              /// CARD
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color:
                  const Color(0xFF0B1220),

                  borderRadius:
                  BorderRadius.circular(
                      20),
                ),

                child: Column(
                  children: [
                    const Text(
                      "For this room, you are",
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color:
                        Color(0xFF9AA0A6),
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    CircleAvatar(
                      radius: 60,
                      backgroundImage:
                      NetworkImage(
                          widget.identity.avatar),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      widget.identity.name
                          .replaceAll(" ", "\n"),
                      textAlign:
                      TextAlign.center,
                      style:
                      const TextStyle(
                        fontSize: 36,
                        fontWeight:
                        FontWeight.w800,
                        height: 1.1,
                        color: Color(
                            0xFFB6F34A),
                      ),
                    ),

                    const SizedBox(
                        height: 16),

                    const Text(
                      "This is your anonymous identifier, visible only to others in this room.",
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color:
                        Color(0xFF9AA0A6),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              /// BUTTON
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {

                    setState(() {
                      _isLoading = true;
                    });

                    final firestore =
                    FirestoreService();

                    await firestore
                        .addMember(
                      roomId:
                      widget.roomId,
                      userId:
                      widget.identity.id,
                      name:
                      widget.identity.name,
                      avatar:
                      widget.identity.avatar,
                    );

                    if (!mounted) return;

                    Navigator
                        .pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ChatScreen(
                              roomId:
                              widget.roomId,
                              identity:
                              widget.identity,
                            ),
                      ),
                    );
                  },

                  style:
                  ElevatedButton
                      .styleFrom(
                    backgroundColor:
                    const Color(
                        0xFFB6F34A),

                    foregroundColor:
                    Colors.black,

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                          16),
                    ),
                  ),

                  child: _isLoading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color:
                      Colors.black,
                    ),
                  )
                      : const Text(
                    "Acknowledge and continue",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}