import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  ProfileService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User get _user {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Sesi login tidak ditemukan.');
    return user;
  }

  String get username =>
      (_user.userMetadata?['username'] as String?)?.trim() ?? '';
  String? get avatarUrl => _user.userMetadata?['avatar_url'] as String?;
  String get email => _user.email ?? '';

  Future<void> updateProfile({
    required String username,
    String? avatarUrl,
  }) async {
    await _client.auth.updateUser(
      UserAttributes(
        data: {
          'username': username.trim(),
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        },
      ),
    );
    await _client.from('profiles').upsert({
      'id': _user.id,
      'username': username.trim(),
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    });
  }

  Future<String> uploadAvatar(XFile image) async {
    final bytes = await image.readAsBytes();
    final extension = image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path = '${_user.id}/avatar.$extension';
    await _client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: 'image/$extension',
          ),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }
}
