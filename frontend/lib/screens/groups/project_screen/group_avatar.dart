import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/group_model.dart';
import '../services/auth_service.dart';

// Avatar carré d'un groupe (52×52 px).

// Deux cas possibles :
// 1. Pas d'URL → affiche l'emoji du groupe 
// 2. URL présente → charge l'image avec le token Bearer,
//   et affiche l'emoji pendant le chargement (fallback).

// Le chargement est fait manuellement (pas de [Image.network])
// car l'API requiert un en-tête d'autorisation.
class GroupAvatar extends StatefulWidget {
  final GroupModel group;

  const GroupAvatar({super.key, required this.group});

  @override
  State<GroupAvatar> createState() => _GroupAvatarState();
}

class _GroupAvatarState extends State<GroupAvatar> {
  // Future initialisé une seule fois dans initState
  Future<Uint8List>? _imageFuture;

  @override
  void initState() {
    super.initState();
    // Ne déclencher le fetch que si une URL est fournie
    if (widget.group.avatarUrl != null) {
      _imageFuture = _fetchImage(widget.group.avatarUrl!);
    }
  }

  // Télécharge l'image avec l'en-tête Authorization.
  // Lance une exception si le serveur répond autre chose que 200.
  Future<Uint8List> _fetchImage(String url) async {
    final token = await AuthService.getStoredToken();
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'image/*',
      },
    );
    if (response.statusCode == 200) return response.bodyBytes;
    throw Exception('Échec du chargement de l\'image (${response.statusCode})');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Couleur de fond tintée selon la couleur du groupe
    final avatarBg = isDark
        ? widget.group.color.withOpacity(0.25)
        : widget.group.color.withOpacity(0.12);

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: avatarBg,
        border: Border.all(
          color: widget.group.color.withOpacity(isDark ? 0.4 : 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: widget.group.avatarUrl == null
          // Cas 1 : pas d'image → afficher l'emoji directement
          ? Center(
              child: Text(
                widget.group.emoji,
                style: const TextStyle(fontSize: 24),
              ),
            )
          // Cas 2 : image à charger de manière asynchrone
          : ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: FutureBuilder<Uint8List>(
                future: _imageFuture,
                builder: (context, snapshot) {
                  // Image prête → l'afficher
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.hasData) {
                    return Image.memory(
                      snapshot.data!,
                      fit: BoxFit.cover,
                      width: 52,
                      height: 52,
                    );
                  }
                  // En cours ou erreur → fallback emoji
                  return Center(
                    child: Text(
                      widget.group.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  );
                },
              ),
            ),
    );
  }
}