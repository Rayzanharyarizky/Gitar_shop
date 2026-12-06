import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/guitar.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login.dart';
import 'guitar_detail_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({super.key});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  int _navIndex = 0;
  int _selectedCategory = 0;
  String _searchQuery = '';
  late Future<List<Guitar>> _guitarsFuture;

  final _categories = const [
    {'id': 0, 'name': 'Semua'},
    {'id': 1, 'name': 'Akustik'},
    {'id': 2, 'name': 'Bass'},
    {'id': 3, 'name': 'Klasik'},
    {'id': 4, 'name': 'Elektrik'},
  ];

  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadGuitars();
  }

  void _loadGuitars() {
    setState(() {
      _guitarsFuture = ApiService.getGuitars(
        search: _searchQuery,
        categoryId: _selectedCategory,
      );
    });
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
    return Scaffold(
      appBar: _navIndex == 2
          ? null
          : AppBar(
              title: Text(
                ['Katalog Gitar', 'Riwayat Pesanan'][_navIndex],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded),
                  tooltip: 'Keluar',
                ),
              ],
            ),
      body: switch (_navIndex) {
        0 => _buildCatalog(),
        1 => const OrderHistoryScreen(),
        _ => ProfileScreen(onLogout: _logout),
      },
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.accent.withValues(alpha: 0.18),
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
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

  Widget _buildCatalog() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Cari nama gitar (misal: Yamaha, Fender)...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (val) {
              _searchQuery = val;
              _loadGuitars();
            },
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final active = _selectedCategory == cat['id'];
              return ChoiceChip(
                label: Text(cat['name'] as String),
                selected: active,
                selectedColor: AppTheme.primary,
                backgroundColor: AppTheme.surface,
                labelStyle: TextStyle(
                  color: active ? AppTheme.onAccent : AppTheme.textMain,
                  fontWeight: FontWeight.w500,
                ),
                side: const BorderSide(color: AppTheme.border),
                onSelected: (_) {
                  _selectedCategory = cat['id'] as int;
                  _loadGuitars();
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<List<Guitar>>(
            future: _guitarsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final guitars = snapshot.data ?? [];
              if (guitars.isEmpty) {
                return const Center(child: Text('Gitar tidak ditemukan'));
              }
              return RefreshIndicator(
                onRefresh: () async => _loadGuitars(),
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: guitars.length,
                  itemBuilder: (_, i) {
                    final g = guitars[i];
                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GuitarDetailScreen(guitar: g),
                          ),
                        );
                        _loadGuitars();
                      },
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: AppTheme.surface,
                                child:
                                    g.imageUrl != null &&
                                        g.imageUrl!.startsWith('http')
                                    ? Image.network(
                                        g.imageUrl!,
                                        fit: BoxFit.cover,
                                      )
                                    : const Icon(
                                        Icons.music_note,
                                        size: 48,
                                        color: AppTheme.textMuted,
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.categoryName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    g.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _rupiah.format(g.price),
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    'Stok: ${g.stock}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
