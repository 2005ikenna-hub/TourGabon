import 'package:flutter/material.dart';
import '../models/repositories/evenement_repository.dart';
import '../models/site_touristique.dart';

class AddEvenementDialog extends StatefulWidget {
  const AddEvenementDialog({
    super.key,
    required this.sites,
    required this.evenementRepository,
  });

  final List<SiteTouristique> sites;
  final EvenementRepository evenementRepository;

  @override
  State<AddEvenementDialog> createState() => _AddEvenementDialogState();
}

class _AddEvenementDialogState extends State<AddEvenementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _descController = TextEditingController();
  final _debutController = TextEditingController();
  final _finController = TextEditingController();

  String? _selectedSiteId;
  bool _isLoading = false;

  static const _forest = Color(0xFF145C43);

  @override
  void initState() {
    super.initState();
    if (widget.sites.isNotEmpty) {
      _selectedSiteId = widget.sites.first.id;
    }
    final now = DateTime.now();
    _debutController.text = _formatDateTime(now);
    _finController.text = _formatDateTime(now.add(const Duration(days: 2)));
  }

  String _formatDateTime(DateTime dt) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${twoDigits(dt.month)}-${twoDigits(dt.day)} ${twoDigits(dt.hour)}:${twoDigits(dt.minute)}:00';
  }

  @override
  void dispose() {
    _titreController.dispose();
    _descController.dispose();
    _debutController.dispose();
    _finController.dispose();
    super.dispose();
  }

  Future<void> _choisirDateHeure(TextEditingController controller) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    controller.text = _formatDateTime(dt);
  }

  Future<void> _soumettre() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedSiteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un site touristique')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await widget.evenementRepository.creerEvenement(
        idSite: _selectedSiteId!,
        titre: _titreController.text.trim(),
        description: _descController.text.trim(),
        debut: _debutController.text.trim(),
        fin: _finController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.event_available_rounded, color: _forest),
          SizedBox(width: 8),
          Text(
            'Ajouter un événement',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 440,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedSiteId,
                  decoration: const InputDecoration(
                    labelText: 'Site touristique associé',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.sites
                      .map((site) => DropdownMenuItem(
                            value: site.id,
                            child: Text(site.nom, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedSiteId = v);
                  },
                  validator: (v) => v == null ? 'Sélectionnez un site' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titreController,
                  decoration: const InputDecoration(
                    labelText: 'Titre de l’événement',
                    hintText: 'Ex: Festival Culturel de Lopé',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description de l’événement',
                    hintText: 'Détails des activités, programme...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _debutController,
                  readOnly: true,
                  onTap: () => _choisirDateHeure(_debutController),
                  decoration: const InputDecoration(
                    labelText: 'Date et heure de début',
                    prefixIcon: Icon(Icons.calendar_today_rounded),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'Date requise' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _finController,
                  readOnly: true,
                  onTap: () => _choisirDateHeure(_finController),
                  decoration: const InputDecoration(
                    labelText: 'Date et heure de fin',
                    prefixIcon: Icon(Icons.event_busy_rounded),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'Date requise' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _soumettre,
          style: FilledButton.styleFrom(backgroundColor: _forest),
          child: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Créer l’événement'),
        ),
      ],
    );
  }
}
