import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/guitar.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login.dart';
import 'add_edit_guitar_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_users_screen.dart';
import '../users/profile_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _navIndex = 0;
  late Future<List<Guitar>> _guitarsFuture;
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _guitarsFuture = ApiService.getGuitars();
  }

  void _loadGuitars() {
    final future = ApiService.getGuitars();
    setState(() => _guitarsFuture = future);
  }

  Future<void> _refreshGuitars() async {
    _loadGuitars();
    await _guitarsFuture;
  }

  void _confirmDelete(Guitar g) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Gitar?'),
        content: Text('Yakin ingin menghapus "${g.name}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await ApiService.deleteGuitar(g.id);
              if (!mounted) return;
              if (ok) {
                _loadGuitars();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal menghapus gitar')),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Kelola Katalog',
      'Pesanan User',
      'Daftar User',
      'Profil Saya',
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_navIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _navIndex,
        children: [
          _buildCatalogManager(),
          const AdminOrdersScreen(),
          const AdminUsersScreen(),
          const ProfileScreen(showAppBar: false),
        ],
      ),
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.onAccent,
              onPressed: () async {
                final changed = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddEditGuitarScreen(),
                  ),
                );
                if (mounted && changed == true) _loadGuitars();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Gitar'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.accent.withValues(alpha: 0.18),
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogManager() {
    return FutureBuilder<List<Guitar>>(
      future: _guitarsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return RefreshIndicator(
            onRefresh: _refreshGuitars,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 300,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Gagal memuat katalog gitar'),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loadGuitars,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final guitars = snapshot.data!;
        if (guitars.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refreshGuitars,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(child: Text('Belum ada gitar di katalog')),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _refreshGuitars,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
            itemCount: guitars.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final g = guitars[i];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child:
                          g.imageUrl != null && g.imageUrl!.startsWith('http')
                          ? Image.network(g.imageUrl!, fit: BoxFit.cover)
                          : Container(
                              color: AppTheme.surface,
                              child: const Icon(Icons.music_note),
                            ),
                    ),
                  ),
                  title: Text(
                    g.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${g.categoryName} • ${_rupiah.format(g.price)} • Stok: ${g.stock}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppTheme.primary,
                        ),
                        onPressed: () async {
                          final changed = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditGuitarScreen(guitar: g),
                            ),
                          );
                          if (mounted && changed == true) _loadGuitars();
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _confirmDelete(g),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
