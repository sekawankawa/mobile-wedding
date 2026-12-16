import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'vendor_api_service.dart';

class VendorPackagesPage extends StatefulWidget {
  const VendorPackagesPage({super.key});

  @override
  State<VendorPackagesPage> createState() => _VendorPackagesPageState();
}

class _VendorPackagesPageState extends State<VendorPackagesPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const List<String> _concepts = [
    'Rumah',
    'Gedung',
    'Hotel',
    'Outdoor',
    'Hybrid',
  ];

  List<Map<String, dynamic>> _packages = [];
  List<Map<String, dynamic>> _services = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final packageRows = await VendorApiService.packages();
      final serviceRows = await VendorApiService.serviceItems();
      if (!mounted) return;
      setState(() {
        _packages = packageRows
            .map(VendorApiService.asMap)
            .where((item) => item.isNotEmpty)
            .toList();
        _services = serviceRows
            .map(VendorApiService.asMap)
            .where((item) => item.isNotEmpty)
            .toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat paket';
        _loading = false;
      });
    }
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _rupiah(dynamic value) {
    final number = (value is num ? value : num.tryParse('$value') ?? 0).toInt();
    final text = number.toString();
    final output = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) output.write('.');
      output.write(text[i]);
    }
    return 'Rp $output';
  }

  Future<void> _toggle(Map<String, dynamic> package) async {
    try {
      await VendorApiService.updatePackage(package['id'].toString(), {
        'isActive': !(package['isActive'] == true),
      });
      await _load();
    } on ApiException catch (e) {
      _msg(e.message);
    } catch (_) {
      _msg('Gagal mengubah status paket');
    }
  }

  Future<void> _delete(Map<String, dynamic> package) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus paket?'),
        content: Text(package['name']?.toString() ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await VendorApiService.deletePackage(package['id'].toString());
      await _load();
    } on ApiException catch (e) {
      _msg(e.message);
    } catch (_) {
      _msg('Gagal menghapus paket');
    }
  }

  Future<void> _openForm([Map<String, dynamic>? existing]) async {
    if (_services.isEmpty) {
      _msg('Tambahkan layanan dulu, lalu gabungkan menjadi paket.');
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PackageForm(
        services: _services,
        existing: existing,
        concepts: _concepts,
      ),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        title: const Text('Paket Saya'),
        backgroundColor: const Color(0xFFFBF1EE),
        foregroundColor: _dark,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _rose,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Paket'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: _packages.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Belum ada paket.\nGabungkan layananmu menjadi paket agar muncul di pencarian user.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _hint),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: _packages.length,
                      itemBuilder: (_, index) => _card(_packages[index]),
                    ),
            ),
    );
  }

  Widget _card(Map<String, dynamic> package) {
    final active = package['isActive'] == true;
    final itemNames = (package['packageItems'] as List? ?? [])
        .map((item) {
          final row = VendorApiService.asMap(item);
          final service = VendorApiService.asMap(row['serviceItem']);
          return service['name']?.toString();
        })
        .whereType<String>()
        .join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    package['name']?.toString() ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _dark,
                    ),
                  ),
                ),
                Switch(
                  value: active,
                  activeThumbColor: _rose,
                  onChanged: (_) => _toggle(package),
                ),
              ],
            ),
            Text(
              '${_rupiah(package['price'])} / ${package['priceUnit'] ?? 'paket'}'
              '${package['concept'] != null ? '  •  ${package['concept']}' : ''}',
              style: const TextStyle(fontSize: 12, color: _rose),
            ),
            if (itemNames.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  itemNames,
                  style: const TextStyle(fontSize: 11, color: _hint),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _openForm(package),
                  child: const Text('Ubah'),
                ),
                TextButton(
                  onPressed: () => _delete(package),
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageForm extends StatefulWidget {
  final List<Map<String, dynamic>> services;
  final Map<String, dynamic>? existing;
  final List<String> concepts;

  const _PackageForm({
    required this.services,
    required this.concepts,
    this.existing,
  });

  @override
  State<_PackageForm> createState() => _PackageFormState();
}

class _PackageFormState extends State<_PackageForm> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  final _minGuests = TextEditingController();
  final _maxGuests = TextEditingController();
  final _theme = TextEditingController();
  String? _concept;
  final Set<String> _selected = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _name.text = existing['name']?.toString() ?? '';
      _price.text = (num.tryParse('${existing['price']}') ?? 0)
          .toInt()
          .toString();
      _desc.text = existing['description']?.toString() ?? '';
      _minGuests.text = existing['minGuests']?.toString() ?? '';
      _maxGuests.text = existing['maxGuests']?.toString() ?? '';
      final tags = existing['tags'];
      _theme.text = tags is List ? tags.join(', ') : '';
      final concept = existing['concept']?.toString();
      _concept = widget.concepts.contains(concept) ? concept : null;
      for (final item in (existing['packageItems'] as List? ?? [])) {
        final row = VendorApiService.asMap(item);
        final service = VendorApiService.asMap(row['serviceItem']);
        final id = service['id'];
        if (id != null) _selected.add(id.toString());
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    _minGuests.dispose();
    _maxGuests.dispose();
    _theme.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = num.tryParse(_price.text.replaceAll(RegExp(r'[^0-9]'), ''));
    void warn(String message) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    if (name.isEmpty) return warn('Nama paket wajib diisi');
    if (price == null) return warn('Harga wajib diisi (angka)');
    if (_selected.isEmpty) return warn('Pilih minimal satu layanan');

    final body = <String, dynamic>{
      'name': name,
      'price': price,
      if (_desc.text.trim().isNotEmpty) 'description': _desc.text.trim(),
      if (_concept != null) 'concept': _concept,
      if (int.tryParse(_minGuests.text.trim()) != null)
        'minGuests': int.parse(_minGuests.text.trim()),
      if (int.tryParse(_maxGuests.text.trim()) != null)
        'maxGuests': int.parse(_maxGuests.text.trim()),
      'tags': _theme.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(10)
          .toList(),
      'serviceItemIds': _selected.toList(),
    };

    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await VendorApiService.createPackage(body);
      } else {
        await VendorApiService.updatePackage(
          widget.existing!['id'].toString(),
          body,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      warn(e.message);
    } catch (_) {
      warn('Gagal menyimpan paket');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'Tambah Paket' : 'Ubah Paket',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama paket'),
            ),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
            ),
            DropdownButtonFormField<String>(
              initialValue: _concept,
              decoration: const InputDecoration(labelText: 'Konsep'),
              items: widget.concepts
                  .map(
                    (concept) =>
                        DropdownMenuItem(value: concept, child: Text(concept)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _concept = value),
            ),
            TextField(
              controller: _theme,
              decoration: const InputDecoration(
                labelText: 'Tema (pisahkan dengan koma)',
                hintText: 'rustic, garden, modern',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minGuests,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tamu min'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxGuests,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tamu maks'),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _desc,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Layanan dalam paket',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            ...widget.services.map((service) {
              final id = service['id'].toString();
              return CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: _selected.contains(id),
                title: Text(service['name']?.toString() ?? '-'),
                onChanged: (value) => setState(() {
                  value == true ? _selected.add(id) : _selected.remove(id);
                }),
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC58A85),
                  foregroundColor: Colors.white,
                ),
                child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
