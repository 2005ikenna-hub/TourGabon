// lib/views/profile_view.dart
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/repositories/site_catalog.dart';
import 'login_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.authController,
    required this.siteCatalog,
  });

  final AuthController authController;
  final SiteCatalog siteCatalog;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late String _selectedLangue;

  bool _isLoading = false;

  static const _forest = Color(0xFF145C43);
  static const _ocean = Color(0xFF167F9C);
  static const _ink = Color(0xFF18352A);
  static const _muted = Color(0xFF77847B);
  static const _cream = Color(0xFFF8F8F3);

  @override
  void initState() {
    super.initState();
    final u = widget.authController.utilisateur;
    _nomController = TextEditingController(text: u?.nom ?? '');
    _selectedLangue = u?.langue ?? 'fr';
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  Future<void> _sauvegarderProfil() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      await widget.authController.modifierProfil(
        nom: _nomController.text,
        langue: _selectedLangue,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $error')),
      );
    }
  }

  void _deconnecter() {
    widget.authController.deconnecter();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginView(
          siteCatalog: widget.siteCatalog,
          authController: widget.authController,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authController.utilisateur;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text(
          'Mon Profil Voyageur',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: user == null
          ? _buildInviteState(context)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Carte En-tête Utilisateur
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _ink.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: _forest,
                          child: Text(
                            user.nom.isNotEmpty ? user.nom[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          user.nom,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(color: _muted, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        // Badge du Type de profil
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: user.estAdmin
                                ? const Color(0xFFFDE8E8)
                                : const Color(0xFFE5F1E9),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                user.estAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.person_pin_rounded,
                                size: 16,
                                color: user.estAdmin ? const Color(0xFFC82333) : _forest,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                user.estAdmin
                                    ? 'Administrateur'
                                    : 'Voyageur ${user.type}',
                                style: TextStyle(
                                  color: user.estAdmin ? const Color(0xFFC82333) : _forest,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Formulaire de modification du profil
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _ink.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informations personnelles',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _nomController,
                            decoration: InputDecoration(
                              labelText: 'Nom complet',
                              prefixIcon: const Icon(Icons.person_outline_rounded, color: _forest),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Le nom ne peut pas être vide';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Langue de l’application',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: const Center(child: Text('🇫🇷 Français')),
                                  selected: _selectedLangue == 'fr',
                                  selectedColor: _forest.withValues(alpha: 0.15),
                                  labelStyle: TextStyle(
                                    color: _selectedLangue == 'fr' ? _forest : _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(() => _selectedLangue = 'fr'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ChoiceChip(
                                  label: const Center(child: Text('🇬🇧 English')),
                                  selected: _selectedLangue == 'en',
                                  selectedColor: _forest.withValues(alpha: 0.15),
                                  labelStyle: TextStyle(
                                    color: _selectedLangue == 'en' ? _forest : _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(() => _selectedLangue = 'en'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _isLoading ? null : _sauvegarderProfil,
                              style: FilledButton.styleFrom(
                                backgroundColor: _forest,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Mettre à jour le profil',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Bouton Déconnexion
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _deconnecter,
                      icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                      label: const Text(
                        'Se déconnecter',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInviteState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_circle_outlined, size: 64, color: _muted),
            const SizedBox(height: 16),
            const Text(
              'Vous naviguez en mode invité',
              style: TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Connectez-vous ou inscrivez-vous pour enregistrer vos préférences et profiter de tous les services.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => LoginView(
                      siteCatalog: widget.siteCatalog,
                      authController: widget.authController,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.login_rounded),
              label: const Text('Se connecter / S’inscrire'),
              style: FilledButton.styleFrom(
                backgroundColor: _forest,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
