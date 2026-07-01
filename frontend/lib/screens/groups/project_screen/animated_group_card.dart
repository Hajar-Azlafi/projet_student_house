import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../blue_colors.dart';
import 'group_avatar.dart';

// Carte animée représentant un groupe dans la liste.

// Animations au montage :
// - **Slide** : glisse de bas en haut (Offset 0.25 → 0)
// - **Fade** : apparaît progressivement
// - Le délai (`index * 60 ms`) crée un effet de cascade sur la liste

// Interaction :
// - `_pressed` déclenche [AnimatedScale] (effet de tap)
// - Navigation vers `/group-detail` via le callback [onTap]
class AnimatedGroupCard extends StatefulWidget {
  final GroupModel group;
  final int index;          // position dans la liste (pour décaler l'animation)
  final VoidCallback onTap; // action au tap (navigation)

  const AnimatedGroupCard({
    super.key,
    required this.group,
    required this.index,
    required this.onTap,
  });

  @override
  State<AnimatedGroupCard> createState() => _AnimatedGroupCardState();
}

class _AnimatedGroupCardState extends State<AnimatedGroupCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  bool _pressed = false; // contrôle l'effet de compression au tap

  @override
  void initState() {
    super.initState();

    // Durée de base + incrément selon la position dans la liste
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + widget.index * 60),
    );

    // Glissement vertical : part du bas (0.25) et remonte à sa position finale
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Fondu enchaîné synchronisé avec le slide
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    // Décalage en cascade : chaque carte attend son tour
    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: GestureDetector(
          // Mise à jour de _pressed pour l'effet de compression
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap(); // déclenche la navigation
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0, // légère compression au tap
            duration: const Duration(milliseconds: 150),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
              decoration: BoxDecoration(
                color: isDark ? Blue.darkCard : Blue.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Blue.darkBorder : Blue.border,
                  width: 0.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    // Avatar (emoji ou image)
                    GroupAvatar(group: widget.group),
                    const SizedBox(width: 14),
                    // Nom, dernier message, membres
                    Expanded(child: _GroupCardInfo(group: widget.group, isDark: isDark)),
                    // Heure, badge non-lus, chevron
                    _GroupCardMeta(group: widget.group, isDark: isDark),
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

//  Sous-widget : informations textuelles (colonne gauche)


// Affiche le nom du groupe, le dernier message et le nombre de membres.
// Extrait en widget privé pour alléger [_AnimatedGroupCardState.build].
class _GroupCardInfo extends StatelessWidget {
  final GroupModel group;
  final bool isDark;

  const _GroupCardInfo({required this.group, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nom du groupe (tronqué si trop long)
        Text(
          group.name,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Blue.title,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),

        // Dernier message : en gras s'il y a des messages non lus
        Text(
          group.lastMessage.isEmpty ? 'Aucun message' : group.lastMessage,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Blue.light : Blue.medium,
            fontWeight: group.unreadCount > 0
                ? FontWeight.w600
                : FontWeight.normal,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 7),

        // Nombre de membres avec icône
        Row(children: [
          Icon(Icons.group_rounded, size: 12, color: Blue.light),
          const SizedBox(width: 4),
          Text(
            '${group.memberCount} membres',
            style: const TextStyle(fontSize: 11, color: Blue.light),
          ),
        ]),
      ],
    );
  }
}

//  Sous-widget : métadonnées (colonne droite)

// Affiche l'heure de la dernière activité, le badge de non-lus
// et le chevron de navigation.
class _GroupCardMeta extends StatelessWidget {
  final GroupModel group;
  final bool isDark;

  const _GroupCardMeta({required this.group, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Heure : colorée en bleu s'il y a des non-lus
        Text(
          group.lastActivityTime,
          style: TextStyle(
            fontSize: 11,
            color: group.unreadCount > 0 ? Blue.primary : Blue.light,
            fontWeight: group.unreadCount > 0
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 8),

        // Badge rouge/bleu avec le compteur de non-lus
        if (group.unreadCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: Blue.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              // Afficher "99+" si le compteur dépasse 99
              group.unreadCount > 99 ? '99+' : '${group.unreadCount}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          const SizedBox(height: 20), // placeholder pour garder l'alignement

        const SizedBox(height: 4),

        // Chevron → indique qu'on peut naviguer dans ce groupe
        Icon(
          Icons.chevron_right_rounded,
          color: isDark ? Blue.darkBorder : Blue.border,
          size: 20,
        ),
      ],
    );
  }
}