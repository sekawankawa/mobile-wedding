import 'package:flutter/material.dart';

import '../../models/json.dart';
import '../../models/matched_package.dart';
import '../../services/api_client.dart';
import '../../services/plan_service.dart';
import '../../services/session.dart';
import '../pencarian/pencarian_page.dart';

class AiHomeSection extends StatefulWidget {
  const AiHomeSection({super.key});

  @override
  State<AiHomeSection> createState() => _AiHomeSectionState();
}

class _AiHomeSectionState extends State<AiHomeSection> {
  static const _rose = Color(0xFFC58A85);
  static const _dark = Color(0xFF493B38);
  static const _hint = Color(0xFFA18F89);

  List<MatchedPackage> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final planId =
          await Session.getPlanId() ??
          '${(await PlanService.current())?['id'] ?? ''}';
      if (planId.isNotEmpty) {
        final items = await PlanService.matches(planId, limit: 5);
        if (mounted) setState(() => _items = items);
      }
    } on ApiException catch (_) {
    } catch (_) {
      // rekomendasi tidak boleh mengganggu beranda
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openSearch() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const PencarianPage()),
  ).then((_) => _load());

  Widget _badge(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFF8E3E0),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.auto_awesome, size: 11, color: _rose),
        const SizedBox(width: 3),
        Text(t, style: const TextStyle(fontSize: 9, color: _rose)),
      ],
    ),
  );

  Widget _card(MatchedPackage p) => GestureDetector(
    onTap: _openSearch,
    child: Container(
      width: 210,
      margin: const EdgeInsets.only(right: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 85,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                p.imageUrl.isEmpty
                    ? Container(
                        color: const Color(0xFFF3D6D0),
                        child: const Icon(Icons.image_outlined, color: _rose),
                      )
                    : Image.network(
                        p.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: const Color(0xFFF3D6D0)),
                      ),
                Positioned(left: 8, top: 8, child: _badge(p.label)),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _rose,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${p.score}% cocok',
                      style: const TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: _dark,
                  ),
                ),
                Text(
                  '${p.vendorName}${p.isWo ? ' · WO' : ''} · ${p.city}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: _hint),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(p.price),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _rose,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (_items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _badge('Recommendation by AI'),
            const SizedBox(height: 8),
            const Text(
              'Isi anggaran, jumlah tamu, venue, dan tema impianmu untuk mendapat rekomendasi paket.',
              style: TextStyle(fontSize: 12, color: _dark),
            ),
            TextButton(
              onPressed: _openSearch,
              child: const Text('Cari rekomendasi'),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _badge('Recommendation by AI'),
            const Spacer(),
            TextButton(
              onPressed: _openSearch,
              child: const Text(
                'Ubah kriteria',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 195,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _items.map(_card).toList(),
          ),
        ),
      ],
    );
  }
}
