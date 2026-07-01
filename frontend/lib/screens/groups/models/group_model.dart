import 'package:flutter/material.dart';

// ─── Enums ───────────────────────────────────────────────────
enum MessageType   { text, file, image }
enum MessageStatus { sending, sent, delivered, read } 
enum FileType      { pdf, image, doc, other }

// ─── GroupModel ──────────────────────────────────────────────
class GroupModel {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final Color color;
  final int memberCount;
  final String lastMessage;
  final String lastActivityTime;
  final int unreadCount;
  final double progress;
  final List<MemberModel> members;
  final String? avatarUrl;
  final bool isAdmin;

  const GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.color,
    required this.memberCount,
    required this.lastMessage,
    required this.lastActivityTime,
    this.unreadCount = 0,
    required this.progress,
    required this.members,
    this.avatarUrl,
    this.isAdmin = false,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      emoji: json['emoji'] ?? '📁',
      color: const Color(0xFF185FA5),
      memberCount: json['members_count'] ?? json['member_count'] ?? 0,
      lastMessage: json['last_message'] ?? '',
      lastActivityTime: _formatActivity(json['last_activity']),
      unreadCount: json['unread_count'] ?? 0,
      progress: (json['progress'] ?? 0).toDouble(),
      members: json['members'] is List
          ? List<MemberModel>.from(
              (json['members'] as List).map((m) => MemberModel.fromJson(m)))
          : [],
      avatarUrl: json['avatar_url'],
      isAdmin: json['is_admin'] ?? false,
    );
  }

  static String _formatActivity(dynamic raw) {
    if (raw == null || raw.toString().isEmpty) return '';
    final date = DateTime.tryParse(raw.toString())?.toLocal();
    if (date == null) return raw.toString();
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day   = DateTime(date.year, date.month, date.day);
    final diff  = today.difference(day).inDays;
    if (diff == 0) {
      return '${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}';
    } else if (diff == 1) {
      return 'Hier';
    } else if (diff < 7) {
      const jours = ['Lun','Mar','Mer','Jeu','Ven','Sam','Dim'];
      return jours[date.weekday - 1];
    } else {
      return '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}';
    }
  }

  Map<String, dynamic> toJson() => {'name': name, 'description': description};
}

// ─── MemberModel ─────────────────────────────────────────────
class MemberModel {
  final String id;
  final String name;
  final String initials;
  final Color avatarColor;
  final bool isAdmin;
  final bool isCurrentUser;
  final String role;

  const MemberModel({
    required this.id,
    required this.name,
    required this.initials,
    required this.avatarColor,
    this.isAdmin = false,
    this.isCurrentUser = false,
    required this.role,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'] ?? '';
    return MemberModel(
      id: json['id'].toString(),
      name: name,
      initials: name.length >= 2
          ? name.substring(0, 2).toUpperCase()
          : name.toUpperCase(),
      avatarColor: const Color(0xFF378ADD),
      isAdmin: json['is_admin'] ?? false,
      isCurrentUser: json['is_current_user'] ?? false,
      role: json['role'] ?? 'Member',
    );
  }
}

// ─── MessageModel ─────────────────────────────────────────────
class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final bool isCurrentUser;
  final MessageType type;
  final String? fileName;
  final String? fileSize;
  final String? fileUrl;
  final MessageStatus status; 

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    required this.isCurrentUser,
    this.type = MessageType.text,
    this.fileName,
    this.fileSize,
    this.fileUrl,
    this.status = MessageStatus.sent, 
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'].toString(),
      senderId: json['user_id']?.toString() ?? '',
      senderName: json['user']?['name'] ?? json['sender_name'] ?? 'Unknown',
      content: json['content'] ?? '',
      timestamp: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      isCurrentUser: json['is_current_user'] ?? false,
      type: json['type'] == 'file'
          ? MessageType.file
          : json['type'] == 'image'
              ? MessageType.image
              : MessageType.text,
      fileName: json['file_name'],
      fileSize: json['file_size'],
      fileUrl: json['file_url'],
      status: _parseStatus(json['status']), 
    );
  }

  static MessageStatus _parseStatus(dynamic s) {
    switch (s?.toString()) {
      case 'read':      return MessageStatus.read;
      case 'delivered': return MessageStatus.delivered;
      case 'sending':   return MessageStatus.sending;
      default:          return MessageStatus.sent;
    }
  }

  //  copyWith pour mise à jour locale du statut
  MessageModel copyWith({MessageStatus? status}) {
    return MessageModel(
      id: id, senderId: senderId, senderName: senderName,
      content: content, timestamp: timestamp, isCurrentUser: isCurrentUser,
      type: type, fileName: fileName, fileSize: fileSize,
      fileUrl: fileUrl, status: status ?? this.status,
    );
  }
}

// ─── SharedFileModel ─────────────────────────────────────────
class SharedFileModel {
  final String id;
  final String name;
  final String size;
  final String uploadedBy;
  final DateTime uploadedAt;
  final FileType fileType;
  final String? url;

  const SharedFileModel({
    required this.id,
    required this.name,
    required this.size,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.fileType,
    this.url,
  });

  factory SharedFileModel.fromJson(Map<String, dynamic> json) {
    return SharedFileModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      size: json['size'] ?? '0 KB',
      uploadedBy: json['user']?['name'] ?? json['uploaded_by'] ?? 'Unknown',
      uploadedAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      fileType: _parseFileType(json['type']?.toString()),
      url: json['url'],
    );
  }

  static FileType _parseFileType(String? type) {
    switch (type) {
      case 'pdf':   return FileType.pdf;
      case 'image': return FileType.image;
      case 'doc':
      case 'docx':  return FileType.doc;
      default:      return FileType.other;
    }
  }
}