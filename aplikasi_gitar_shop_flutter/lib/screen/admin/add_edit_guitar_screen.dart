import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/guitar.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class AddEditGuitarScreen extends StatefulWidget {
  final Guitar? guitar;
  const AddEditGuitarScreen({super.key, this.guitar});

  @override
  State<AddEditGuitarScreen> createState() => _AddEditGuitarScreenState();
}

class _AddEditGuitarScreenState extends State<AddEditGuitarScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _categoryId = 1;
  File? _imageFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.guitar != null) {
      _nameCtrl.text = widget.guitar!.name;
      _priceCtrl.text = widget.guitar!.price.toInt().toString();
      _stockCtrl.text = widget.guitar!.stock.toString();
      _descCtrl.text = widget.guitar!.description;
      _categoryId = widget.guitar!.categoryId;
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty ||
        _priceCtrl.text.isEmpty ||
        _stockCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama, harga, dan stok wajib diisi')),
      );
      return;
    }
    setState(() => _saving = true);
    final ok = await ApiService.saveGuitar(
      id: widget.guitar?.id,
      name: _nameCtrl.text.trim(),
      categoryId: _categoryId,
      price: _priceCtrl.text.trim(),
      stock: _stockCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      imageFile: _imageFile,
    );
    setState(() => _saving = false);

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan data gitar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.guitar == null ? 'Tambah Gitar' : 'Edit Gitar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 42,
                            color: AppTheme.textMuted,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ketuk untuk pilih foto gitar',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Gitar'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Jenis Gitar'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Akustik')),
                DropdownMenuItem(value: 2, child: Text('Bass')),
                DropdownMenuItem(value: 3, child: Text('Klasik')),
                DropdownMenuItem(value: 4, child: Text('Elektrik')),
              ],
              onChanged: (v) => setState(() => _categoryId = v ?? 1),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: AppTheme.onAccent,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Simpan Gitar'),
            ),
          ],
        ),
      ),
    );
  }
}
