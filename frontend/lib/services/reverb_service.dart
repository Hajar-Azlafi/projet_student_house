import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dart_pusher_channels/dart_pusher_channels.dart';

class ReverbService {
  ReverbService._();
  static final ReverbService instance = ReverbService._();

  PusherChannelsClient? _client;
  bool _initialized = false;
  final Set<String> _subscribedGroups = {};

  // ── Détecte l'host selon la plateforme ───────────────────────────────
  static String get _reverbHost {
    if (kIsWeb) return '127.0.0.1';           // Navigateur web sur le même PC
    // Pour Android émulateur → 10.0.2.2
    // Pour appareil physique → mettez l'IP de votre PC (ex: 192.168.1.X)
    return '10.0.2.2';  // ← changez si appareil physique
  }

  // ── Initialise la connexion Reverb ───────────────────────────────────
Future<void> init() async {
    if (_initialized) return;

    try {
      final options = PusherChannelsOptions.fromHost(
        scheme: 'ws',
        host: _reverbHost,
        key: 'studenthousekey',
        port: 8080,
        shouldSupplyMetadataQueries: true,
        metadata: PusherChannelsOptionsMetadata.byDefault(),
      );

      _client = PusherChannelsClient.websocket(
        options: options,
        connectionErrorHandler: (exception, trace, reconnect) {
          debugPrint('❌ Reverb erreur: $exception');
          _initialized = false;
          Future.delayed(const Duration(seconds: 3), reconnect);
        },
      );

      _client!.onConnectionEstablished.listen((_) {
        debugPrint('✅ Reverb connecté sur $_reverbHost:8080');
        _resubscribeAll();
      });

      await _client!.connect();
      _initialized = true;
    } catch (e) {
      debugPrint('❌ Reverb init échoué: $e');
      _initialized = false;
    }
  }
  // ── Ré-abonner après reconnexion ─────────────────────────────────────
  final Map<String, Map<String, String>> _groupsCache = {};

  void _resubscribeAll() {
    for (final entry in _groupsCache.entries) {
      _doSubscribe(
        groupId: entry.key,
        groupName: entry.value['name']!,
        currentUserId: entry.value['userId']!,
      );
    }
  }

  // ── S'abonner aux messages d'un groupe ──────────────────────────────
  Future<void> subscribeToGroup({
    required String groupId,
    required String groupName,
    required String currentUserId,
  }) async {
    // ✅ Sauvegarde pour reconnexion
    _groupsCache[groupId] = {'name': groupName, 'userId': currentUserId};

    if (_client == null) {
      await init();
    }

    if (_subscribedGroups.contains(groupId)) return;

    _doSubscribe(
      groupId: groupId,
      groupName: groupName,
      currentUserId: currentUserId,
    );
  }

  void _doSubscribe({
    required String groupId,
    required String groupName,
    required String currentUserId,
  }) {
    try {
      final channel = _client!.publicChannel(
        'group.$groupId',
        forceCreateNewInstance: false,
      );

      channel.bind('message.sent').listen((event) {
        final rawData = event.data;
        if (rawData == null) return;

        try {
          final data = rawData is String
              ? jsonDecode(rawData) as Map<String, dynamic>
              : rawData as Map<String, dynamic>;

          // ✅ Ignore les messages de l'utilisateur courant
          final senderId = data['user_id']?.toString() ?? '';
          if (senderId == currentUserId) return;

          final senderName =
              data['user']?['name'] ?? data['sender_name'] ?? 'Quelqu\'un';
          final content = data['content']?.toString() ?? '';
          final type = data['type']?.toString() ?? 'text';

          final String body;
          switch (type) {
            case 'image':
              body = '🖼️ $senderName a partagé une image';
              break;
            case 'file':
              body = '📎 $senderName a partagé : $content';
              break;
            default:
              final preview =
                  content.length > 60 ? '${content.substring(0, 60)}...' : content;
              body = '$senderName : $preview';
          }

         

          debugPrint('🔔 Notif reçue: $groupName — $body');
        } catch (e) {
          debugPrint('❌ Parse erreur message: $e');
        }
      });

      channel.subscribeIfNotUnsubscribed();
      _subscribedGroups.add(groupId);
      debugPrint('📡 Abonné: group.$groupId');
    } catch (e) {
      debugPrint('❌ Subscribe échoué group.$groupId: $e');
    }
  }

  // ── Se désabonner ────────────────────────────────────────────────────
  void unsubscribeFromGroup(String groupId) {
    _subscribedGroups.remove(groupId);
    _groupsCache.remove(groupId);
  }

  // ── Déconnexion totale ───────────────────────────────────────────────
  Future<void> disconnect() async {
    await _client?.disconnect();
    _client = null;
    _initialized = false;
    _subscribedGroups.clear();
  }
}