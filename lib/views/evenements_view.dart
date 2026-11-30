import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/evenement.dart';
import '../models/repositories/evenement_repository.dart';

class EvenementsView extends StatefulWidget {
  const EvenementsView({
    super.key,
    required this.evenementRepository,
    this.authController,
  });

  final EvenementRepository evenementRepository;
  final AuthController? authController;

  @override
  State<EvenementsView> createState() => _EvenementsViewState();
}

class _EvenementsViewState extends State<EvenementsView> {
  final _searchController = TextEditingController();
  List<Evenement> _evenements = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _filtreFiltre = 'Tous'; // 'Tous', 'Avenir', 'Passes'

  static const _forest = Color(0xFF145C43);
  static const _ocean = Color(0xFF167F9C);
  static const _ink = Color(0xFF18352A);
  static const _muted = Color(0xFF77847B);
  static const _canvas = Color(0xFFF7F8F3);

  @override
  void initState() {
    super.initState();
    _chargerEvenements();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _chargerEvenements() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final langue = widget.authController?.langue ?? 'fr';
      final list = await widget.evenementRepository.obtenirEvenements(langue: langue);
      if (!mounted) return;
      setState(() {
        _evenements = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  List<Evenement> get _evenementsFiltres {
    final query = _searchController.text.trim().toLowerCase();
    final maintenant = DateTime.now();

    return _evenements.where((e) {
      final matchesQuery = query.isEmpty ||
          e.titre.toLowerCase().contains(query) ||
          e.description.toLowerCase().contains(query) ||
          e.nomSite.toLowerCase().contains(query);

      if (!matchesQuery) return false;

      DateTime? dateFin = DateTime.tryParse(e.dateFin);
      if (dateFin == null) return true;

      if (_filtreFiltre == 'Avenir') {
        return dateFin.isAfter(maintenant);
      } else if (_filtreFiltre == 'Passes') {
        return dateFin.isBefore(maintenant);
      }
      return true;
    }).toList();
  }

  Widget _buildStatutBadge(String debut, String fin) {
    final now = DateTime.now();
    final dtDebut = DateTime.tryParse(debut);
    final dtFin = DateTime.tryParse(fin);

    Color color = Colors.grey;
    String label = 'Événement';
    IconData icon = Icons.event_note_rounded;

    if (dtDebut != null && dtFin != null) {
      if (now.isAfter(dtDebut) && now.isBefore(dtFin)) {
        color = const Color(0xFF16A34A);
        label = 'En cours 🟢';
        icon = Icons.play_circle_fill_rounded;
      } else if (now.isBefore(dtDebut)) {
        color = const Color(0xFF2563EB);
        label = 'À venir 🔵';
        icon = Icons.event_rounded;
      } else {
        color = Colors.grey;
        label = 'Terminé ⚪';
        icon = Icons.event_available_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _evenementsFiltres;

    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _chargerEvenements,
          child: Column(
            children: [
              // En-tête de la vue Événements
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _forest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.event_seat_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AGENDA CULTUREL',
                                style: TextStyle(
                                  color: _forest,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Découvrez les événements du Gabon',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: _ocean),
                          onPressed: _chargerEvenements,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Barre de recherche
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un événement ou un site...',
                        prefixIcon: const Icon(Icons.search_rounded, color: _forest),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Chips de filtre (Tous, À venir, Passés)
                    Row(
                      children: [
                        FilterChip(
                          label: const Text('Tous'),
                          selected: _filtreFiltre == 'Tous',
                          selectedColor: _forest.withValues(alpha: 0.15),
                          labelStyle: TextStyle(
                            color: _filtreFiltre == 'Tous' ? _forest : _ink,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setState(() => _filtreFiltre = 'Tous'),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('À venir / En cours'),
                          selected: _filtreFiltre == 'Avenir',
                          selectedColor: _forest.withValues(alpha: 0.15),
                          labelStyle: TextStyle(
                            color: _filtreFiltre == 'Avenir' ? _forest : _ink,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setState(() => _filtreFiltre = 'Avenir'),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Passés'),
                          selected: _filtreFiltre == 'Passes',
                          selectedColor: _forest.withValues(alpha: 0.15),
                          labelStyle: TextStyle(
                            color: _filtreFiltre == 'Passes' ? _forest : _ink,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) => setState(() => _filtreFiltre = 'Passes'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Liste des événements
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _hasError
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_off_rounded, size: 48, color: _muted),
                                const SizedBox(height: 12),
                                const Text('Impossible de charger l’agenda'),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: _chargerEvenements,
                                  style: FilledButton.styleFrom(backgroundColor: _forest),
                                  child: const Text('Réessayer'),
                                ),
                              ],
                            ),
                          )
                        : list.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_busy_rounded, size: 48, color: _muted),
                                    SizedBox(height: 12),
                                    Text('Aucun événement trouvé'),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                itemCount: list.length,
                                itemBuilder: (context, index) {
                                  final item = list[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(18),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.titre,
                                                  style: const TextStyle(
                                                    color: _ink,
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              _buildStatutBadge(item.dateDebut, item.dateFin),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on_rounded, size: 16, color: _forest),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.nomSite,
                                                style: const TextStyle(
                                                  color: _forest,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            item.description,
                                            style: const TextStyle(
                                              color: _ink,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: _canvas,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.calendar_month_rounded, size: 16, color: _ocean),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    'Du ${item.dateDebut} au ${item.dateFin}',
                                                    style: const TextStyle(
                                                      color: _ink,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
