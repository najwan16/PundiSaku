import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pundi_saku/screens/auth_page.dart';
import 'package:pundi_saku/services/auth_service.dart';
import 'package:pundi_saku/services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileService = ProfileService();
  final _picker = ImagePicker();
  bool _loading = false;
  String? _name;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _name = _profileService.username;
    _avatarUrl = _profileService.avatarUrl;
  }

  Future<void> _editProfile() async {
    final controller = TextEditingController(text: _name);
    XFile? selectedImage;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Edit profil'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Nama pengguna'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    selectedImage = await _picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                    );
                    setDialogState(() {});
                  },
                  icon: const Icon(Icons.photo),
                  label: Text(
                    selectedImage == null
                        ? 'Pilih foto profil'
                        : 'Foto dipilih',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
    if (result != true || controller.text.trim().isEmpty) {
      controller.dispose();
      return;
    }
    setState(() => _loading = true);
    try {
      String? avatarUrl = _avatarUrl;
      if (selectedImage != null)
        avatarUrl = await _profileService.uploadAvatar(selectedImage!);
      await _profileService.updateProfile(
        username: controller.text,
        avatarUrl: avatarUrl,
      );
      if (!mounted) return;
      setState(() {
        _name = controller.text.trim();
        _avatarUrl = avatarUrl;
        _loading = false;
      });
      _message('Profil berhasil diperbarui.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('Profil gagal diperbarui: $error');
    } finally {
      controller.dispose();
    }
  }

  Future<void> _changePassword() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah kata sandi'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Kata sandi baru'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != true) {
      controller.dispose();
      return;
    }
    if (controller.text.length < 6) {
      controller.dispose();
      _message('Kata sandi minimal 6 karakter.');
      return;
    }
    setState(() => _loading = true);
    try {
      await _profileService.updatePassword(controller.text);
      if (mounted) {
        setState(() => _loading = false);
        _message('Kata sandi berhasil diubah.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _loading = false);
        _message('Gagal mengubah kata sandi: $error');
      }
    } finally {
      controller.dispose();
    }
  }

  void _message(String message) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari PundiSaku?'),
        content: const Text('Sesi Anda akan diakhiri pada perangkat ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (_name == null || _name!.isEmpty)
        ? 'Pengguna PundiSaku'
        : _name!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF011A5A),
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: ListView(
          children: [
            Container(
              color: const Color(0xFF011A5A),
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage: _avatarUrl == null
                        ? null
                        : NetworkImage(_avatarUrl!),
                    child: _avatarUrl == null
                        ? const Icon(
                            Icons.person,
                            size: 56,
                            color: Color(0xFF827BFF),
                          )
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _profileService.email,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            _item(Icons.person_outline, 'Nama', _editProfile),
            _item(Icons.lock_outline, 'Kata Sandi', _changePassword),
            _item(
              Icons.settings_outlined,
              'Pengaturan',
              () => _showInfo(
                'Pengaturan',
                'Pengaturan notifikasi dan preferensi akan tersedia pada pengembangan berikutnya.',
              ),
            ),
            _item(
              Icons.help_outline,
              'Bantuan',
              () => _showInfo(
                'Bantuan',
                'Hubungi tim PundiSaku jika mengalami kendala pada aplikasi.',
              ),
            ),
            _item(Icons.logout, 'Log Out', _logout),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, String title, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: const Color(0xFF011A5A)),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: _loading ? null : onTap,
  );

  void _showInfo(String title, String message) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}
