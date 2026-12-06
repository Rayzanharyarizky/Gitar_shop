import 'package:flutter/material.dart';
import '../../models/users.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UserModel>>(
      future: ApiService.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return const Center(child: Text('Belum ada user terdaftar'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final u = users[i];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                  child: u.profileImageUrl != null &&
                          u.profileImageUrl!.isNotEmpty
                      ? ClipOval(
                          child: Image.network(
                            u.profileImageUrl!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _userInitial(u.name),
                          ),
                        )
                      : _userInitial(u.name),
                ),
                title: Text(
                  u.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(u.email),
                trailing: Chip(
                  label: Text(
                    u.role.toUpperCase(),
                    style: const TextStyle(fontSize: 11),
                  ),
                  backgroundColor: u.role == 'admin'
                      ? AppTheme.accent.withValues(alpha: 0.18)
                      : AppTheme.bg,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _userInitial(String name) {
    return Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'U',
      style: const TextStyle(
        color: AppTheme.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
