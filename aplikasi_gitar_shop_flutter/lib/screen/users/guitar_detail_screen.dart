import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/guitar.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class GuitarDetailScreen extends StatefulWidget {
  final Guitar guitar;
  const GuitarDetailScreen({super.key, required this.guitar});

  @override
  State<GuitarDetailScreen> createState() => _GuitarDetailScreenState();
}

class _GuitarDetailScreenState extends State<GuitarDetailScreen> {
  int _qty = 1;
  String _paymentMethod = 'QRIS';
  final _addressCtrl = TextEditingController();
  bool _submitting = false;
  final _rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  void _openCheckoutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final total = widget.guitar.price * _qty;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Checkout Pesanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumlah Beli', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _qty > 1 ? () => setModalState(() => _qty--) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$_qty', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: _qty < widget.guitar.stock ? () => setModalState(() => _qty++) : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['QRIS', 'COD'].map((method) {
                      final selected = _paymentMethod == method;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Center(child: Text(method)),
                            selected: selected,
                            selectedColor: AppTheme.primary,
                            labelStyle: TextStyle(color: selected ? AppTheme.onAccent : AppTheme.textMain),
                            onSelected: (_) => setModalState(() => _paymentMethod = method),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_paymentMethod == 'QRIS')
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.qr_code_2_rounded, size: 40, color: AppTheme.primary),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Scan QRIS GitarMart saat pesanan dikonfirmasi atau bayar melalui e-wallet/m-banking.',
                              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Alamat Pengiriman Lengkap'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Bayar', style: TextStyle(color: AppTheme.textMuted)),
                      Text(_rupiah.format(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _submitting
                        ? null
                        : () async {
                            if (_addressCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alamat wajib diisi')));
                              return;
                            }
                            setModalState(() => _submitting = true);
                            try {
                              final res = await ApiService.createOrder(
                                guitarId: widget.guitar.id,
                                quantity: _qty,
                                paymentMethod: _paymentMethod,
                                address: _addressCtrl.text.trim(),
                              );
                              if (!mounted || !ctx.mounted) return;
                              setModalState(() => _submitting = false);
                              final message = res['message'] as String;
                              if (res['success'] != true) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(message)),
                                );
                                return;
                              }
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(message)),
                              );
                              Navigator.pop(context);
                            } on Exception catch (error) {
                              if (ctx.mounted) {
                                setModalState(() => _submitting = false);
                              }
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Pesanan gagal dikirim: $error'),
                                ),
                              );
                            }
                          },
                    child: _submitting
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppTheme.onAccent, strokeWidth: 2))
                        : const Text('Konfirmasi Pesanan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guitar;
    return Scaffold(
      appBar: AppBar(title: Text(g.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 280,
              width: double.infinity,
              color: AppTheme.surface,
              child: g.imageUrl != null && g.imageUrl!.startsWith('http')
                  ? Image.network(g.imageUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.music_note, size: 72, color: AppTheme.textMuted),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(g.categoryName, style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                  const SizedBox(height: 10),
                  Text(g.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(_rupiah.format(g.price), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                  const SizedBox(height: 8),
                  Text('Sisa Stok: ${g.stock} unit', style: const TextStyle(color: AppTheme.textMuted)),
                  const Divider(height: 28, color: AppTheme.border),
                  const Text('Spesifikasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(g.specifications, style: const TextStyle(color: AppTheme.textMuted, height: 1.5)),
                  const SizedBox(height: 16),
                  const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(g.description, style: const TextStyle(color: AppTheme.textMuted, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: g.stock > 0 ? _openCheckoutSheet : null,
            child: Text(g.stock > 0 ? 'Pesan Sekarang' : 'Stok Habis'),
          ),
        ),
      ),
    );
  }
}