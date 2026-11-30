// lib/views/register_view.dart
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/site_controller.dart';
import '../models/repositories/site_catalog.dart';
import 'discover_view.dart';
import 'login_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key, required this.siteCatalog, this.authController});

  final SiteCatalog siteCatalog;
  final AuthController? authController;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthController _auth = widget.authController ?? AuthController();

  String _selectedType = 'Local'; // 'Local' ou 'Étranger'
  String _selectedLangue = 'fr'; // 'fr' ou 'en'
  bool _obscurePassword = true;
  bool _isLoading = false;

  static const _gabonGreen = Color(0xFF009E49);
  static const _gabonYellow = Color(0xFFFCD116);
  static const _gabonBlue = Color(0xFF003DA5);
  static const _ink = Color(0xFF10251B);

  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      await _auth.inscrire(
        nom: _nomController.text.trim(),
        email: email,
        motDePasse: password,
        type: _selectedType,
        langue: _selectedLangue,
      );

      // Connexion automatique après inscription réussie
      await _auth.connecter(email, password);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compte créé avec succès ! Bienvenue sur TourGabon.')),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DiscoverView(
            controller: SiteController(widget.siteCatalog, langue: _auth.langue),
            authController: _auth,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : ${error.toString()}')),
      );
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_gabonGreen, Color(0xFF0A4E2B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Drapeaux / Bande Tricolore
                    Container(
                      height: 6,
                      width: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: const LinearGradient(
                          colors: [_gabonGreen, _gabonYellow, _gabonBlue],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 40,
                        color: _gabonGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'INSCRIPTION',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Créez votre compte pour explorer le Gabon',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFE2F0E7),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Formulaire d'inscription
                    Container(
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _nomController,
                              keyboardType: TextInputType.name,
                              decoration: InputDecoration(
                                labelText: 'Nom complet',
                                prefixIcon: const Icon(Icons.person_outline_rounded, color: _gabonGreen),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: _gabonGreen, width: 2),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Veuillez entrer votre nom';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Adresse e-mail',
                                prefixIcon: const Icon(Icons.email_outlined, color: _gabonGreen),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: _gabonGreen, width: 2),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty || !value.contains('@')) {
                                  return 'Veuillez entrer un e-mail valide';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Mot de passe (6 car. min.)',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, color: _gabonGreen),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: _gabonGreen, width: 2),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'Mot de passe de 6 caractères minimum';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Type de profil',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ChoiceChip(
                                  label: const Text('Local (Gabon)'),
                                  selected: _selectedType == 'Local',
                                  selectedColor: _gabonGreen.withValues(alpha: 0.15),
                                  labelStyle: TextStyle(
                                    color: _selectedType == 'Local' ? _gabonGreen : _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(() => _selectedType = 'Local'),
                                ),
                                ChoiceChip(
                                  label: const Text('Étranger'),
                                  selected: _selectedType == 'Étranger',
                                  selectedColor: _gabonGreen.withValues(alpha: 0.15),
                                  labelStyle: TextStyle(
                                    color: _selectedType == 'Étranger' ? _gabonGreen : _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(() => _selectedType = 'Étranger'),
                                ),
                                ChoiceChip(
                                  avatar: const Icon(Icons.star_rounded, size: 16, color: Color(0xFFD97706)),
                                  label: const Text('Influenceur'),
                                  selected: _selectedType == 'Influenceur',
                                  selectedColor: const Color(0xFFFEF3C7),
                                  labelStyle: TextStyle(
                                    color: _selectedType == 'Influenceur' ? const Color(0xFFB45309) : _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(() => _selectedType = 'Influenceur'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Langue préférée',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Center(child: Text('🇫🇷 Français')),
                                    selected: _selectedLangue == 'fr',
                                    selectedColor: _gabonGreen.withValues(alpha: 0.15),
                                    labelStyle: TextStyle(
                                      color: _selectedLangue == 'fr' ? _gabonGreen : _ink,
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
                                    selectedColor: _gabonGreen.withValues(alpha: 0.15),
                                    labelStyle: TextStyle(
                                      color: _selectedLangue == 'en' ? _gabonGreen : _ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    onSelected: (_) => setState(() => _selectedLangue = 'en'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _isLoading ? null : _handleRegister,
                              style: FilledButton.styleFrom(
                                backgroundColor: _gabonGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'Créer mon compte',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => LoginView(
                                      siteCatalog: widget.siteCatalog,
                                      authController: _auth,
                                    ),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: _gabonBlue,
                              ),
                              child: const Text(
                                'Déjà un compte ? Se connecter',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '© 2026 TourGabon — République Gabonaise',
                      style: TextStyle(
                        color: Color(0xB3FFFFFF),
                        fontSize: 11,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
