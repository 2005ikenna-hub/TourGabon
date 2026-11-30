import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/repositories/evenement_repository.dart';

class EventsView extends StatefulWidget {
  const EventsView({super.key, required this.isLocal});

  final bool isLocal;

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  final EvenementRepository _repository = EvenementRepository();
  late Future<List<Map<String, dynamic>>> _events;

  @override
  void initState() {
    super.initState();
    _events = _loadEvents();
  }

  Future<List<Map<String, dynamic>>> _loadEvents() async {
    try {
      final events = await _repository.obtenirAgendaActuel();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('tourgabon_events_cache', jsonEncode(events));
      return events;
    } catch (error) {
      final preferences = await SharedPreferences.getInstance();
      final cached = preferences.getString('tourgabon_events_cache');
      if (cached == null) rethrow;
      final decoded = jsonDecode(cached);
      if (decoded is! List) rethrow;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((event) => Map<String, dynamic>.from(event))
          .toList();
    }
  }

  void _refresh() {
    setState(() => _events = _loadEvents());
  }

  DateTime? _date(Object? value) {
    if (value is DateTime) return value;
    if (value == null) return null;
    return DateTime.tryParse(value.toString().replaceFirst(' ', 'T'));
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Date à confirmer';
    const months = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year} · '
        '${date.hour.toString().padLeft(2, '0')}h'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _events,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 130),
                    const Icon(Icons.event_busy, size: 52, color: Colors.grey),
                    const SizedBox(height: 14),
                    const Text(
                      'L’agenda est momentanément indisponible.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: _refresh,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ),
                  ],
                );
              }
              final events = snapshot.data ?? const [];
              final now = DateTime.now();
              final weekEnd = now.add(const Duration(days: 7));
              final thisWeek = events.where((event) {
                final start = _date(event['date_debut']);
                final end = _date(event['date_fin']);
                return start != null &&
                    start.isBefore(weekEnd) &&
                    (start.isAfter(now) || end?.isAfter(now) == true);
              }).toList();
              final displayed = thisWeek.isNotEmpty ? thisWeek : events;
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Agenda du Gabon',
                            style: TextStyle(
                              color: Color(0xFF18352A),
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.isLocal
                                ? 'Spécial Local · sorties et événements à venir'
                                : 'Événements à découvrir pendant votre séjour',
                            style: const TextStyle(color: Color(0xFF77847B)),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F1E9),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  color: Color(0xFF145C43),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    thisWeek.isNotEmpty
                                        ? '${thisWeek.length} sortie${thisWeek.length == 1 ? '' : 's'} cette semaine'
                                        : 'Prochains rendez-vous au Gabon',
                                    style: const TextStyle(
                                      color: Color(0xFF145C43),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (displayed.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Aucun événement à venir pour le moment.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                      sliver: SliverList.separated(
                        itemCount: displayed.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final event = displayed[index];
                          final date = _date(event['date_debut']);
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(color: Color(0xFFE7EDE7)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE7F1E9),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          _dateLabel(date),
                                          style: const TextStyle(
                                            color: Color(0xFF145C43),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    event['titre']?.toString() ??
                                        event['nom']?.toString() ??
                                        'Événement',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF18352A),
                                    ),
                                  ),
                                  if (event['nom_site'] != null) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      event['nom_site'].toString(),
                                      style: const TextStyle(
                                        color: Color(0xFF167F9C),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                  if (event['description'] != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      event['description'].toString(),
                                      style: const TextStyle(
                                        color: Color(0xFF53645A),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
