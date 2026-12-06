import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  late Future<List<OrderModel>> _ordersFuture;
  final Set<int> _updatingOrderIds = {};
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _statuses = [
    'Menunggu Konfirmasi',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService.getAllOrders();
  }

  void _refresh() {
    final future = ApiService.getAllOrders();
    setState(() => _ordersFuture = future);
  }

  Future<void> _refreshAndWait() async {
    _refresh();
    await _ordersFuture;
  }

  void _changeStatus(OrderModel o) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _statuses.map((s) {
            return ListTile(
              title: Text(s),
              trailing: o.status == s
                  ? const Icon(Icons.check, color: AppTheme.primary)
                  : null,
              onTap: () async {
                Navigator.pop(sheetContext);
                if (s != o.status) await _updateStatus(o, s);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _updateStatus(OrderModel order, String status) async {
    if (_updatingOrderIds.contains(order.id)) return;
    setState(() => _updatingOrderIds.add(order.id));

    try {
      final updated = await ApiService.updateOrderStatus(order.id, status);
      if (!mounted) return;
      if (updated) {
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status pesanan berhasil diperbarui')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui status pesanan')),
        );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status pesanan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingOrderIds.remove(order.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrderModel>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return RefreshIndicator(
            onRefresh: _refreshAndWait,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(child: Text('Gagal memuat pesanan')),
                ),
              ],
            ),
          );
        }
        final orders = snapshot.data!;
        if (orders.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refreshAndWait,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(child: Text('Belum ada pesanan masuk')),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _refreshAndWait,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final o = orders[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Order #${o.id} • ${o.userName ?? "User"}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            o.paymentMethod,
                            style: const TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${o.guitarName} (${o.quantity}x) — ${_rupiah.format(o.totalPrice)}',
                      ),
                      Text(
                        'Alamat: ${o.address}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Status: ${o.status}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: _updatingOrderIds.contains(o.id)
                              ? null
                              : () => _changeStatus(o),
                          child: _updatingOrderIds.contains(o.id)
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Konfirmasi / Ubah'),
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
    );
  }
}


