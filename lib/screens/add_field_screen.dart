import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class AddFieldScreen extends StatefulWidget {
  final AppState state;
  const AddFieldScreen({required this.state, super.key});
  @override State<AddFieldScreen> createState() => _S();
}

class _S extends State<AddFieldScreen> {
  String? _pid;
  String _crop = 'wheat';
  final _sow = TextEditingController();
  final _harv = TextEditingController();

  @override void initState() { super.initState(); if (widget.state.parcels.isNotEmpty) _pid = widget.state.parcels.first.id; }

  bool get _blocked => _pid != null && widget.state.parcelHasActiveCrop(_pid!);

  @override
  Widget build(BuildContext context) {
    final parcels = widget.state.parcels;
    final sel = parcels.where((p) => p.id == _pid).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Ekim Kaydı')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: C.card, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: C.shadow, blurRadius: 4, offset: const Offset(0, 2))]),
          child: parcels.isEmpty
            ? Column(children: [
                const Icon(Icons.warning_amber, size: 40, color: C.warn),
                const SizedBox(height: 10),
                Text('Önce tarla tanımlamalısınız', style: GoogleFonts.dmSans(fontSize: 14, color: C.textDim)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppDropdown(label: 'TARLA SEÇİN', value: _pid ?? parcels.first.id,
                  items: parcels.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} — ${p.area} da'))).toList(),
                  onChanged: (v) => setState(() => _pid = v)),

                if (sel != null) ...[
                  const SizedBox(height: 10),
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
                    child: Text('${sel.il}/${sel.ilce} · ${sel.koy} · ${sel.area} da', style: GoogleFonts.dmSans(fontSize: 12, color: C.textDim))),
                ],

                if (_blocked) ...[
                  const SizedBox(height: 12),
                  Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: C.danger.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(12), border: Border.all(color: C.danger.withValues(alpha: 0.2))),
                    child: Row(children: [
                      const Icon(Icons.block, size: 22, color: C.danger), const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Bu tarlada aktif ekim var!', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: C.danger)),
                        Text('Hasat yapılmadan yeni ekim yapılamaz.', style: GoogleFonts.dmSans(fontSize: 11, color: C.textDim)),
                      ])),
                    ])),
                ],

                if (!_blocked) ...[
                  const SizedBox(height: 16),
                  // EXPANDED CROP SELECTOR
                  Text('ÜRÜN SEÇİN', style: GoogleFonts.dmSans(fontSize: 11, color: C.textMuted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: crops.map((c) => GestureDetector(
                    onTap: () => setState(() => _crop = c.value),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _crop == c.value ? c.color.withValues(alpha: 0.15) : C.bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _crop == c.value ? c.color : C.border, width: _crop == c.value ? 2 : 1),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(c.emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(c.label, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: _crop == c.value ? FontWeight.w700 : FontWeight.w500, color: _crop == c.value ? c.color : C.text)),
                      ]),
                    ),
                  )).toList()),

                  const SizedBox(height: 16),
                  DatePickerInput(label: 'EKİM TARİHİ', controller: _sow),
                  const SizedBox(height: 14),
                  DatePickerInput(label: 'TAHMİNİ HASAT', controller: _harv),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: ElevatedButton.icon(
                    onPressed: () {
                      if (_sow.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ekim tarihi seçmeden kaydedemezsiniz!'), backgroundColor: C.danger));
                        return;
                      }
                      widget.state.addField(Field(
                        id: widget.state.uid(), parcelId: _pid ?? parcels.first.id, crop: _crop,
                        sowingDate: dateToIso(_sow.text), harvestDate: dateToIso(_harv.text),
                      ));
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                    label: Text('Ekim Kaydı Oluştur', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: C.accent, minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  )),
                ],
              ]),
        ),
      ]),
    );
  }
}
