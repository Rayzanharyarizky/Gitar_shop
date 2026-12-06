import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<OrderModel>> _ordersFuture;
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService.getMyOrders();
  }

  void _refreshOrders() {
    final future = ApiService.getMyOrders();
    setState(() => _ordersFuture = future);
  }

  Future<void> _refreshAndWait() async {
    _refreshOrders();
    await _ordersFuture;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Diproses':
        return Colors.blue.shade700;
      case 'Dikirim':
        return Colors.orange.shade800;
      case 'Selesai':
        return Colors.green.shade700;
      case 'Dibatalkan':
        return Colors.red.shade700;
      default:
        return AppTheme.accent;
    }
  }

  void _showOrderDetail(OrderModel o) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Detail Pesanan #${o.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Produk: ${o.guitarName}'),
            Text('Jumlah: ${o.quantity} unit'),
            Text('Metode Bayar: ${o.paymentMethod}'),
            Text('Total: ${_rupiah.format(o.totalPrice)}'),
            const SizedBox(height: 8),
            Text('Alamat: ${o.address}'),
            const Divider(height: 20),
            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  o.status,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _statusColor(o.status),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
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
              children: [
                SizedBox(
                  height: 300,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Gagal memuat riwayat pesanan'),
                        TextButton(
                          onPressed: _refreshOrders,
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
        final orders = snapshot.data!;
        if (orders.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refreshAndWait,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(child: Text('Belum ada riwayat pemesanan')),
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
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final o = orders[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text(
                    o.guitarName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${o.quantity} unit • ${o.paymentMethod} • ${_rupiah.format(o.totalPrice)}',
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(o.status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          o.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _statusColor(o.status),
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOrderDetail(o),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
