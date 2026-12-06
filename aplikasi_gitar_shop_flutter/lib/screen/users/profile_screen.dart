import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/users.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onLogout;
  final bool showAppBar;

  const ProfileScreen({super.key, this.onLogout, this.showAppBar = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  UserModel? _profile;
  String _role = '';
  File? _selectedImage;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ApiService.getProfile();
      if (!mounted) return;
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      setState(() {
        _profile = profile;
        _role = profile.role;
        _error = null;
        _loading = false;
      });
    } on Exception catch (error) {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      _nameController.text = prefs.getString('name') ?? '';
      _emailController.text = prefs.getString('email') ?? '';
      setState(() {
        _role = prefs.getString('role') ?? '';
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _chooseImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _selectedImage = File(image.path));
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama tidak boleh kosong')));
      return;
    }

    setState(() => _saving = true);
    try {
      final profile = await ApiService.updateProfile(
        name: _nameController.text,
        imageFile: _selectedImage,
      );
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _role = profile.role;
        _emailController.text = profile.email;
        _selectedImage = null;
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _avatar() {
    final image = _selectedImage;
    final imageUrl = _profile?.profileImageUrl;
    Widget content;
    if (image != null) {
      content = Image.file(image, fit: BoxFit.cover);
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      content = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(
          Icons.person_rounded,
          size: 56,
          color: AppTheme.textMuted,
        ),
      );
    } else {
      content = const Icon(
        Icons.person_rounded,
        size: 56,
        color: AppTheme.textMuted,
      );
    }
    return ClipOval(
      child: Container(
        width: 120,
        height: 120,
        color: AppTheme.surface,
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Profil Saya'),
              actions: [
                if (widget.onLogout != null)
                  IconButton(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout_rounded),
                    tooltip: 'Keluar',
                  ),
              ],
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildProfileForm(),
    );
  }

  Widget _buildProfileForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_error!, style: const TextStyle(color: AppTheme.textMuted)),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        setState(() => _loading = true);
                        _loadProfile();
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Center(
            child: Column(
              children: [
                _avatar(),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _chooseImage,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Pilih foto profil'),
                ),
                const Text(
                  'JPEG, PNG, atau WebP (maks. 5 MB)',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Peran akun',
              prefixIcon: Icon(Icons.verified_user_outlined),
            ),
            child: Text(_role.toUpperCase()),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _saveProfile,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.onAccent,
                    ),
                  )
                : const Text('Simpan Profil'),
          ),
        ],
      ),
    );
  }
}
