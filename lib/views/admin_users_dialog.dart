import 'package:flutter/material.dart';

import '../models/repositories/utilisateur_repository.dart';
import '../models/utilisateur.dart';

class AdminUsersDialog extends StatefulWidget {
  const AdminUsersDialog({super.key, required this.utilisateurRepository});

  final UtilisateurRepository utilisateurRepository;

  @override
  State<AdminUsersDialog> createState() => _AdminUsersDialogState();
}

class _AdminUsersDialogState extends State<AdminUsersDialog> {
  List<Utilisateur> _users = [];
  bool _isLoading = true;
  String? _error;

  static const _forest = Color(0xFF145C43);
  static const _ink = Color(0xFF18352A);

  @override
  void initState() {
    super.initState();
    _chargerUtilisateurs();
  }

  Future<void> _chargerUtilisateurs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final list = await widget.utilisateurRepository
          .obtenirTousLesUtilisateurs();
      if (!mounted) return;
      setState(() {
        _users = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _ouvrirFormulaireAjout() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => _AddUserDialog(repository: widget.utilisateurRepository),
    );

    if (res == true) {
      _chargerUtilisateurs();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nouvel utilisateur créé avec succès !')),
      );
    }
  }

  Future<void> _changerRole(Utilisateur user) async {
    String nouveauRole = user.type;
    final roles = ['Local', 'Étranger', 'Influenceur', 'Admin'];

    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Modifier le rôle de ${user.nom}'),
        content: StatefulBuilder(
          builder: (ctx2, setStateModal) {
            return RadioGroup<String>(
              groupValue: nouveauRole,
              onChanged: (value) {
                if (value != null) setStateModal(() => nouveauRole = value);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: roles.map((role) {
                  return RadioListTile<String>(
                    title: Text(role == 'Influenceur' ? 'Influenceur ⭐' : role),
                    value: role,
                  );
                }).toList(),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(nouveauRole),
            style: FilledButton.styleFrom(backgroundColor: _forest),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );

    if (res != null && res != user.type) {
      try {
        await widget.utilisateurRepository.modifierUtilisateurParAdmin(
          id: user.id,
          type: res,
        );
        _chargerUtilisateurs();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rôle de ${user.nom} mis à jour : $res')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  Future<void> _supprimerUtilisateur(Utilisateur user) async {
    final conf = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Voulez-vous vraiment supprimer l’utilisateur ${user.nom} (${user.email}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (conf == true) {
      try {
        await widget.utilisateurRepository.supprimerUtilisateur(user.id);
        _chargerUtilisateurs();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Utilisateur ${user.nom} supprimé.')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  Widget _buildRoleBadge(String type) {
    Color bg;
    Color fg;
    IconData icon;
    String label = type;

    switch (type) {
      case 'Admin':
        bg = const Color(0xFFFDE8E8);
        fg = const Color(0xFFC82333);
        icon = Icons.admin_panel_settings_rounded;
        label = 'Admin';
        break;
      case 'Influenceur':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        icon = Icons.star_rounded;
        label = 'Influenceur ⭐';
        break;
      case 'Étranger':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        icon = Icons.public_rounded;
        label = 'Étranger';
        break;
      case 'Local':
      default:
        bg = const Color(0xFFE5F1E9);
        fg = _forest;
        icon = Icons.person_pin_rounded;
        label = 'Local';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 600,
        height: 600,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.manage_accounts_rounded,
                  color: _forest,
                  size: 28,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Gestion des Utilisateurs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _ouvrirFormulaireAjout,
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Ajouter'),
                  style: FilledButton.styleFrom(backgroundColor: _forest),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Erreur : $_error'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _chargerUtilisateurs,
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    )
                  : _users.isEmpty
                  ? const Center(child: Text('Aucun utilisateur trouvé'))
                  : ListView.separated(
                      itemCount: _users.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final u = _users[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _forest.withValues(alpha: 0.1),
                            child: Text(
                              u.nom.isNotEmpty ? u.nom[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                color: _forest,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            u.nom,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(u.email),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildRoleBadge(u.type),
                              IconButton(
                                tooltip: 'Changer le rôle',
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: Colors.blueAccent,
                                ),
                                onPressed: () => _changerRole(u),
                              ),
                              IconButton(
                                tooltip: 'Supprimer',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => _supprimerUtilisateur(u),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog({required this.repository});

  final UtilisateurRepository repository;

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  String _selectedType = 'Local';
  String _selectedLangue = 'fr';
  bool _isLoading = false;

  static const _forest = Color(0xFF145C43);
  static const _types = ['Local', 'Étranger', 'Influenceur', 'Admin'];

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _soumettre() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      await widget.repository.creerUtilisateurParAdmin(
        nom: _nomController.text.trim(),
        email: _emailController.text.trim(),
        motDePasse: _passController.text,
        type: _selectedType,
        langue: _selectedLangue,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Créer un utilisateur'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Email valide requis'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe (6 min.)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? '6 car. min.' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Rôle / Type d’utilisateur',
                    border: OutlineInputBorder(),
                  ),
                  items: _types
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(t == 'Influenceur' ? 'Influenceur ⭐' : t),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedLangue,
                  decoration: const InputDecoration(
                    labelText: 'Langue préférée',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
                    DropdownMenuItem(value: 'en', child: Text('🇬🇧 English')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedLangue = v);
                  },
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
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : const Text('Créer l’utilisateur'),
        ),
      ],
    );
  }
}
