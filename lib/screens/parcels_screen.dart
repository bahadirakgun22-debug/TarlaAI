import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class ParcelsScreen extends StatelessWidget {
  final AppState state;
  const ParcelsScreen({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarla Tanımları')),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(context, null), backgroundColor: C.accent, foregroundColor: Colors.white, child: const Icon(Icons.add)),
      body: state.parcels.isEmpty
        ? const Center(child: EmptyState('Henüz tarla tanımlanmamış', icon: Icons.landscape_outlined))
        : ListView(padding: const EdgeInsets.all(16), children: state.parcels.map((p) => _card(context, p)).toList()),
    );
  }

  Widget _card(BuildContext context, Parcel p) {
    final fc = state.fields.where((f) => f.parcelId == p.id).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: C.accentLight, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.landscape, size: 22, color: C.accent)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: C.text)),
          const SizedBox(height: 3),
          Text('${p.il} / ${p.ilce}', style: GoogleFonts.dmSans(fontSize: 12, color: C.textMuted)),
          if (p.koy.isNotEmpty || p.bolge.isNotEmpty)
            Text('${p.koy}${p.koy.isNotEmpty && p.bolge.isNotEmpty ? " · " : ""}${p.bolge}', style: GoogleFonts.dmSans(fontSize: 11, color: C.textDim)),
          const SizedBox(height: 3),
          Text('${p.area} dekar', style: GoogleFonts.ibmPlexMono(fontSize: 13, fontWeight: FontWeight.w600, color: C.accent)),
          if (fc > 0) Padding(padding: const EdgeInsets.only(top: 4), child: Text('$fc aktif ekim', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: C.sky))),
        ])),
        Column(children: [
          // Edit button
          IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: C.accentDim), onPressed: () => _showForm(context, p)),
          // Delete button
          IconButton(icon: Icon(Icons.delete_outline, size: 18, color: C.danger.withValues(alpha: 0.6)), onPressed: () {
            showDialog(context: context, builder: (_) => AlertDialog(
              title: Text('"${p.name}" Sil?'),
              content: fc > 0 ? Text('Bu tarlaya ait $fc ekim kaydı ve tüm işlemler de silinecek!', style: const TextStyle(color: C.danger)) : null,
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
                TextButton(onPressed: () { state.removeParcel(p.id); Navigator.pop(context); }, child: const Text('Sil', style: TextStyle(color: C.danger))),
              ],
            ));
          }),
        ]),
      ]),
    );
  }

  // ═══ ADD / EDIT FORM ═══
  void _showForm(BuildContext context, Parcel? existing) {
    final isEdit = existing != null;
    final name = TextEditingController(text: existing?.name ?? '');
    final il = TextEditingController(text: existing?.il ?? 'Edirne');
    final ilce = TextEditingController(text: existing?.ilce ?? '');
    final koy = TextEditingController(text: existing?.koy ?? '');
    final bolge = TextEditingController(text: existing?.bolge ?? '');
    final area = TextEditingController(text: existing?.area ?? '');

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: C.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEdit ? 'Tarla Düzenle' : 'Yeni Tarla Tanımla', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: C.text)),
          const SizedBox(height: 16),
          AppInput(label: 'TARLA ADI', hint: 'Kuzey Tarla', controller: name),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: AppInput(label: 'İL', hint: 'Edirne', controller: il)),
            const SizedBox(width: 8),
            Expanded(child: AppInput(label: 'İLÇE', hint: 'Merkez', controller: ilce)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: AppInput(label: 'KÖY / MAHALLE', hint: 'Karaağaç', controller: koy)),
            const SizedBox(width: 8),
            Expanded(child: AppInput(label: 'BÖLGE', hint: 'Trakya', controller: bolge)),
          ]),
          const SizedBox(height: 10),
          AppInput(label: 'ALAN (DEKAR)', hint: '120', controller: area, keyboardType: TextInputType.number),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: () {
              final parcel = Parcel(
                id: existing?.id ?? state.uid(),
                name: name.text.isNotEmpty ? name.text : 'Tarla',
                il: il.text, ilce: ilce.text, koy: koy.text, bolge: bolge.text, area: area.text,
              );
              if (isEdit) { state.editParcel(parcel); } else { state.addParcel(parcel); }
              Navigator.pop(context);
            },
            icon: Icon(isEdit ? Icons.save : Icons.check, size: 16, color: Colors.white),
            label: Text(isEdit ? 'Güncelle' : 'Kaydet', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          )),
        ])),
      ),
    );
  }
}
