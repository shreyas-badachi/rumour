import 'package:flutter/material.dart';

import '../../../core/services/firestore_service.dart';
import '../../../core/services/identity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../chat/view/identity_screen.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final TextEditingController _roomController =
  TextEditingController();
  bool _isLoading = false;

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
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF111827),
                ),
                child: const Icon(
                  Icons.key,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Join A Room",
                style: AppTextStyles.title,
              ),

              const SizedBox(height: 12),

              const Text(
                "Enter the code to join the anon chat room",
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle,
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _roomController,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  letterSpacing: 12,
                  fontSize: 22,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor:
                  AppColors.inputBackground,
                  hintText: "— — — —",
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    setState(() => _isLoading = true);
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
                    setState(() => _isLoading = false);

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
                    backgroundColor:AppColors.primary,
                    foregroundColor: Colors.black,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                      :const Text(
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