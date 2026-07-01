import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../create_group/create_group_sheet.dart';
import '../blue_colors.dart';
import 'projects_state.dart';
import 'projects_appbar.dart';
import 'group_search_bar.dart';
import 'animated_group_card.dart';

// Écran principal "Projets" — liste des groupes de l'utilisateur.

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen>
    with TickerProviderStateMixin, ProjectsStateMixin {
  // Animation globale d'apparition de l'écran
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animation d'entrée (600 ms, courbe douce)
    _fadeController = AnimationController(
      vsync: this,//Flutter kay3ref belli had screen hiya li kat3ti l frames,Mlli l'écran ma kayb9ach visible l'animation katw9ef
      //this est un ticker provider grace à TickerProviderStateMixin
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(//Courbe d'animation pour un effet plus fluide
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();// Lancer l'animation d'entrée

    // Écouter les changements dans la barre de recherche
    searchController.addListener(onSearch);

    // Lancer l'init (auth + fetch groupes + Reverb)
    initAndLoad();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    disposeState(); // nettoyage du mixin (timer + searchController)
    super.dispose();
  }

  // ── Ouvre le bottom sheet de création de groupe ─────────────
  void _openCreateGroup() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateGroupSheet(
        onGroupCreated: (GroupModel group) async {
          // Ajouter en tête de liste sans recharger toute la liste
          setState(() {
            allGroups.insert(0, group);
            filteredGroups = allGroups;
          });
          // Abonner immédiatement au canal Reverb du nouveau groupe
          await subscribeToSingleGroup(group);
        },
      ),
    );
  }

  //  BUILD
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Blue.darkBg : Blue.bg,
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Blue.primary))
          : error != null
              ? _buildError(isDark)
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: CustomScrollView(
                    slivers: [
                      // AppBar collapsible (fichier séparé)
                      ProjectsAppBar(isDark: isDark),

                      // Barre de recherche (fichier séparé)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: GroupSearchBar(
                            controller: searchController,
                            isDark: isDark,
                          ),
                        ),
                      ),

                      // Compteur de résultats
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                          child: Text(
                            'Mes Groupes (${filteredGroups.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Blue.light : Blue.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),

                      // Liste ou état vide
                      filteredGroups.isEmpty
                          ? SliverFillRemaining(child: _buildEmptyState(isDark))
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => AnimatedGroupCard(
                                  group: filteredGroups[index],
                                  index: index,
                                  onTap: () {
                                    // Naviguer vers le détail du groupe
                                    Navigator.pushNamed(
                                      context,
                                      '/group-detail',
                                      arguments: {'group': filteredGroups[index]},
                                    ).then((_) => silentRefreshGroups());
                                  },
                                ),
                                childCount: filteredGroups.length,
                              ),
                            ),

                      // Espace en bas pour le FAB
                      const SliverToBoxAdapter(child: SizedBox(height: 100)),
                    ],
                  ),
                ),
      floatingActionButton: _buildFAB(),
    );
  }

  // ── Bouton flottant ─────────────────────────────────────────
  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _openCreateGroup,
      backgroundColor: Blue.primary,
      elevation: 0,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text(
        'Nouveau Groupe',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  // ── État vide (liste filtrée sans résultat) ─────────────────
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark
                  ? Blue.darkCard
                  : Blue.border,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.group_off_rounded,
              size: 40,
              color: isDark ? Blue.darkBorder : Blue.light,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun groupe trouvé',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Blue.light : Blue.medium,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Crée ton premier groupe ci-dessous',
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? Blue.light.withOpacity(0.5)
                  : Blue.light,
            ),
          ),
        ],
      ),
    );
  }

  // ── État d'erreur réseau ────────────────────────────────────
  Widget _buildError(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 48,
            color: isDark ? Blue.light : Blue.medium,
          ),
          const SizedBox(height: 12),
          Text(
            'Erreur de chargement',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Blue.title,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                isLoading = true;
                error = null;
              });
              loadGroups(); // réessayer le fetch
            },
            style: TextButton.styleFrom(foregroundColor: Blue.primary),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}