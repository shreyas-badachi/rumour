import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../features/chat/model/user_identity_model.dart';

class IdentityService {
  static const _uuid = Uuid();

  Future<UserIdentity> getIdentity(
      String roomId) async {
    final prefs =
    await SharedPreferences.getInstance();

    final key = "identity_$roomId";

    final savedIdentity =
    prefs.getString(key);

    if (savedIdentity != null) {
      print("Using saved identity");

      return UserIdentity.fromJson(
          jsonDecode(savedIdentity));
    }

    print("Generating new identity");

    final response = await http
        .get(Uri.parse(
        "https://randomuser.me/api/"));

    final data = jsonDecode(response.body);

    final firstName =
    data["results"][0]["name"]["first"];

    final lastName =
    data["results"][0]["name"]["last"];

    final avatar =
    data["results"][0]["picture"]
    ["thumbnail"];

    final identity = UserIdentity(
      id: _uuid.v4(),
      name: "$firstName $lastName",
      avatar: avatar,
    );

    await prefs.setString(
      key,
      jsonEncode(identity.toJson()),
    );

    return identity;
  }
}