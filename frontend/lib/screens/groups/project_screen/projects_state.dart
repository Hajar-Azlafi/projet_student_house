import 'dart:async';
import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../controllers/group_controller.dart';
import '../services/auth_service.dart';
import '../../../services/reverb_service.dart';

// Mixin qui contient **toute la logique métier** de l'écran Projets.

// Séparé de la partie visuelle pour garder le build() lisible.
// Gère : authentification, chargement des groupes, polling, recherche,
// et les souscriptions Reverb (WebSocket temps réel).
mixin ProjectsStateMixin<T extends StatefulWidget> on State<T> {
  // ── Contrôleurs ───────────────────────────────────────────
  final TextEditingController searchController = TextEditingController();
  final GroupController _groupController = GroupController();

  // ── État de la liste ──────────────────────────────────────
  List<GroupModel> filteredGroups = [];
  List<GroupModel> allGroups = [];
  bool isLoading = true;
  String? error;
  String? currentUserId;

  // ── Polling (rafraîchissement automatique toutes les 15 s) ─
  Timer? _groupPollTimer;

  //  INITIALISATION

  // Point d'entrée : vérifie l'auth, récupère l'utilisateur,
  // initialise Reverb, puis charge les groupes.
  Future<void> initAndLoad() async {
    // 1. Vérifier si l'utilisateur est connecté
    final isAuth = await AuthService.isAuthenticated();
    if (!mounted) return;

    if (!isAuth) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // 2. Récupérer l'ID de l'utilisateur connecté (une seule fois)
    final currentUser = await AuthService.getStoredUser();
    currentUserId = currentUser?['id']?.toString() ?? '';

    // 3. Initialiser la connexion WebSocket (Reverb / Laravel Echo)
    await ReverbService.instance.init();

    // 4. Charger les groupes depuis l'API
    await loadGroups();

    // 5. Démarrer le polling en arrière-plan
    startGroupPolling();
  }

  // =========================================================
  //  CHARGEMENT & RAFRAÎCHISSEMENT
  // =========================================================

  // Point d'entrée : vérifie l'auth, récupère l'utilisateur,
  // initialise Reverb, puis charge les groupes.
  Future<void> loadGroups() async {
    try {
      final groups = await _groupController.fetchGroups();
      if (!mounted) return;

      setState(() {
        allGroups = groups;
        filteredGroups = groups;
        isLoading = false;
      });

      // Abonner tous les groupes aux notifications temps réel
      await _subscribeToGroups(groups);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  /// Rafraîchissement **silencieux** : pas de spinner, juste une mise à jour.
  /// Appelé automatiquement par le polling et après navigation vers un groupe.
  Future<void> silentRefreshGroups() async {
    try {
      final groups = await _groupController.fetchGroups();
      if (!mounted) return;

      // Conserver le filtre de recherche actif pendant le refresh
      final query = searchController.text.toLowerCase();
      setState(() {
        allGroups = groups;
        filteredGroups = query.isEmpty
            ? groups
            : groups
                .where((g) =>
                    g.name.toLowerCase().contains(query) ||
                    g.description.toLowerCase().contains(query))
                .toList();
      });

      // Abonner les nouveaux groupes apparus depuis le dernier refresh
      await _subscribeToGroups(groups);
    } catch (_) {
      // Silencieux : on ne perturbe pas l'UI si le réseau échoue
    }
  }

  // =========================================================
  //  POLLING
  // =========================================================

  /// Démarre un timer qui appelle [silentRefreshGroups] toutes les 15 secondes.
  /// Le `??=` garantit qu'on ne crée pas deux timers en parallèle.
  void startGroupPolling() {
    _groupPollTimer ??= Timer.periodic(
      const Duration(seconds: 15),
      (_) => silentRefreshGroups(),
    );
  }

  // =========================================================
  //  RECHERCHE
  // =========================================================

  /// Filtre la liste locale en temps réel quand l'utilisateur tape.
  /// Pas de requête réseau : on filtre [allGroups] déjà en mémoire.
  void onSearch() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredGroups = allGroups
          .where((g) =>
              g.name.toLowerCase().contains(query) ||
              g.description.toLowerCase().contains(query))
          .toList();
    });
  }

  // =========================================================
  //  REVERB (WebSocket)
  // =========================================================

  /// Souscrit chaque groupe à son canal Reverb pour recevoir
  /// les nouveaux messages en temps réel dans le dashboard.
  Future<void> _subscribeToGroups(List<GroupModel> groups) async {
    if (currentUserId == null || currentUserId!.isEmpty) return;
    for (final group in groups) {
      await ReverbService.instance.subscribeToGroup(
        groupId: group.id,
        groupName: group.name,
        currentUserId: currentUserId!,
      );
    }
  }

  /// Souscrit un **seul** groupe (appelé après création d'un nouveau groupe).
  Future<void> subscribeToSingleGroup(GroupModel group) async {
    if (currentUserId == null || currentUserId!.isEmpty) return;
    await ReverbService.instance.subscribeToGroup(
      groupId: group.id,
      groupName: group.name,
      currentUserId: currentUserId!,
    );
  }

  // =========================================================
  //  NETTOYAGE
  // =========================================================

  /// Libère toutes les ressources quand le widget est détruit.
  void disposeState() {
    _groupPollTimer?.cancel();
    searchController.dispose();
  }
}