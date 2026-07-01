import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../goals_screen.dart';

class AddRitualSheet extends StatefulWidget {
  final VoidCallback onAdded;
  final ApiService apiService;

  const AddRitualSheet({super.key, required this.onAdded, required this.apiService});

  @override
  State<AddRitualSheet> createState() => _AddRitualSheetState();
}

class _AddRitualSheetState extends State<AddRitualSheet> {
  final PageController _pageCtrl = PageController();
  int _step = 0;

  RoomObject? _selectedObject;
  final _titleCtrl = TextEditingController();
  String _freq = 'daily';
  int _xp = 30;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageCtrl.animateToPage(_step + 1, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
    setState(() => _step++);
  }

  void _prevPage() {
    _pageCtrl.animateToPage(_step - 1, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
    setState(() => _step--);
  }

  Future<void> _save() async {
    if (_selectedObject == null || _titleCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);

    final success = await widget.apiService.addGoal(
      _titleCtrl.text.trim(),
      _selectedObject!.emoji,
      _xp,
      _freq,
    );

    setState(() => _saving = false);

    if (success && mounted) {
      widget.onAdded();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = ['Choisir un objet', 'Nommer', 'Confirmer'];

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              width: 36, height: 4,
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: List.generate(3, (i) => Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: i <= _step ? const Color(0xFF4F46E5) : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                )),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Étape ${_step + 1}/3 — ${stepTitles[_step]}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: _step1()),
                  Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: _step2()),
                  Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: _step3()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Choisis un objet pour ta chambre',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        const SizedBox(height: 4),
        const Text('Chaque élément modélise un comportement ou un objectif.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.85,
            ),
            itemCount: kRoomObjects.length,
            itemBuilder: (_, i) {
              final obj = kRoomObjects[i];
              final sel = _selectedObject?.emoji == obj.emoji;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedObject = obj;
                  _xp = obj.xpBase;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF4F46E5).withOpacity(0.06) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel ? const Color(0xFF4F46E5) : const Color(0xFFE2E8F0), width: sel ? 1.5 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(obj.emoji, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 6),
                      Text(obj.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: sel ? const Color(0xFF1E293B) : const Color(0xFF64748B), fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
                      const SizedBox(height: 2),
                      Text('${obj.xpBase} XP', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5), foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFF1F5F9), disabledForegroundColor: const Color(0xFF94A3B8),
            minimumSize: const Size(double.infinity, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          onPressed: _selectedObject != null ? _nextPage : null,
          child: const Text('Continuer →', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _step2() {
    final freqs = {'daily': 'Quotidien', 'triweekly': '3x / Semaine', 'weekly': 'Hebdo', 'once': 'Unique'};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
            child: Text(_selectedObject?.emoji ?? '', style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          const Text('Configuration de l\'intitulé',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ]),
        const SizedBox(height: 20),
        const Text('NOM DU RITUEL', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        TextField(
          controller: _titleCtrl,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Color(0xFF1E293B), fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Ex: Rangement du bureau d\'étude...',
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            filled: true, fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.5)),
          ),
        ),
        const SizedBox(height: 20),
        const Text('FRÉQUENCE EXIGÉE', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: freqs.entries.map((e) {
            final sel = _freq == e.key;
            return ChoiceChip(
              label: Text(e.value), selected: sel,
              selectedColor: const Color(0xFF4F46E5).withOpacity(0.1), backgroundColor: Colors.white,
              labelStyle: TextStyle(fontSize: 12, color: sel ? const Color(0xFF4F46E5) : const Color(0xFF64748B), fontWeight: sel ? FontWeight.bold : FontWeight.normal),
              side: BorderSide(color: sel ? const Color(0xFF4F46E5) : const Color(0xFFE2E8F0)),
              onSelected: (_) => setState(() => _freq = e.key),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Text('VALEUR DE RECOMPENSE (XP)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold, letterSpacing: 1)),
            const Spacer(),
            Text('$_xp XP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
          ],
        ),
        Slider(
          min: 10, max: 100, divisions: 9, value: _xp.toDouble(),
          activeColor: const Color(0xFF4F46E5), inactiveColor: const Color(0xFFE2E8F0),
          onChanged: (v) => setState(() => _xp = v.round()),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE2E8F0)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _prevPage,
                child: const Text('Retour', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5), foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFF1F5F9), disabledForegroundColor: const Color(0xFF94A3B8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _titleCtrl.text.trim().length >= 2 ? _nextPage : null,
                child: const Text('Suivant', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          Text(value, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _step3() {
    final freqLabel = {'daily': 'Quotidien', 'triweekly': '3x / Semaine', 'weekly': 'Hebdomadaire', 'once': 'Ponctuel'}[_freq] ?? _freq;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Vérification des paramètres', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_selectedObject?.emoji ?? '', style: const TextStyle(fontSize: 36)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(_titleCtrl.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFF1F5F9), height: 24),
              _buildPreviewRow("Allocation accordée :", "+$_xp XP"),
              _buildPreviewRow("Fréquence d'appel :", freqLabel),
              _buildPreviewRow("Scope d'exécution :", "Workspace local"),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.05), borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.15)),
          ),
          child: const Text(
            'L\'élément sera injecté visuellement dans la pièce. Validez pour terminer l\'opération.',
            style: TextStyle(fontSize: 12, color: Color(0xFF0F766E), height: 1.3),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
              onPressed: _prevPage,
              child: const Text('Ajuster', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Placer dans la chambre ✓', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}