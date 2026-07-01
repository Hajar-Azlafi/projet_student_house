import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../../../models/group_model.dart';

class ChatBubble extends StatelessWidget {
  final MessageModel message;

  const ChatBubble({super.key, required this.message});

  String formatTime(DateTime time) =>
      "${time.hour}:${time.minute.toString().padLeft(2, '0')}";

  void _openFile(BuildContext context) {
    final url = message.fileUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URL du fichier introuvable')),
      );
      return;
    }
    final ext = (message.fileName ?? '').split('.').last.toLowerCase();
    if (ext == 'pdf') { _downloadFile(url, message.fileName ?? 'file'); return; }
    html.window.open(url, '_blank');
  }

  Future<void> _downloadFile(String url, String filename) async {
    try {
      final req = await html.HttpRequest.request(url, method: 'GET', responseType: 'blob');
      final blob = req.response as html.Blob;
      final objectUrl = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement;
      anchor
        ..href = objectUrl
        ..download = filename.isNotEmpty ? filename : 'download'
        ..style.display = 'none';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(objectUrl);
    } catch (_) {
      html.window.open(url, '_blank');
    }
  }

  void _showImagePreview(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.5, maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  cacheWidth: 1280,
                  cacheHeight: 960,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, size: 40),
                ),
              ),
            ),
            Positioned(
              top: 8, right: 8,
              child: Material(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(20),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isImage(String? f) {
    if (f == null) return false;
    return ['jpg','jpeg','png','gif','webp'].contains(f.split('.').last.toLowerCase());
  }

  IconData _getFileIcon(String f) {
    switch (f.split('.').last.toLowerCase()) {
      case 'pdf':  return Icons.picture_as_pdf_rounded;
      case 'jpg': case 'jpeg': case 'png': case 'gif': case 'webp':
        return Icons.image_rounded;
      case 'doc': case 'docx': return Icons.description_rounded;
      case 'xls': case 'xlsx': return Icons.table_chart_rounded;
      case 'zip': case 'rar':  return Icons.folder_zip_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  String _getFileExtension(String f) =>
      f.contains('.') ? f.split('.').last.toUpperCase() : 'Fichier';

  //  Indicateur de statut message (✔ envoyé / ✔✔ reçu / ✔✔ bleu lu)
  Widget _buildStatus() {
    switch (message.status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 12, height: 12,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white54),
        );
      case MessageStatus.sent:
        return const Icon(Icons.check_rounded, size: 14, color: Colors.white54);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all_rounded, size: 14, color: Colors.white54);
      case MessageStatus.read:
        return const Icon(Icons.done_all_rounded, size: 14, color: Color(0xFF90CAF9));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMe = message.isCurrentUser;
    final isImageMsg = message.type == MessageType.image ||
        (message.type == MessageType.file && _isImage(message.fileName));

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        constraints: const BoxConstraints(maxWidth: 280),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 3),
                child: Text(message.senderName,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: Color(0xFF378ADD))),
              ),

            // ── IMAGE inline ──
            if (isImageMsg && message.fileUrl != null)
              GestureDetector(
                onTap: () => _showImagePreview(context, message.fileUrl!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 16),
                      ),
                      child: Image.network(
                        message.fileUrl!,
                        width: 220,
                        height: 160,
                        fit: BoxFit.cover,
                        cacheWidth: 660,
                        cacheHeight: 480,
                        loadingBuilder: (_, child, p) => p == null ? child
                            : Container(width: 220, height: 160,
                                color: const Color(0xFFEFF6FF),
                                child: const Center(child: CircularProgressIndicator(
                                    color: Color(0xFF185FA5), strokeWidth: 2))),
                        errorBuilder: (_, __, ___) => Container(
                            width: 220, height: 120, color: const Color(0xFFEFF6FF),
                            child: const Center(child: Icon(Icons.broken_image_rounded,
                                color: Color(0xFF85B7EB), size: 40))),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatTime(message.timestamp),
                          style: const TextStyle(fontSize: 10, color: Color(0xFFAAAAAA))),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          _buildStatus(),
                        ],
                      ],
                    ),
                  ],
                ),
              )

            // ── FICHIER ou TEXTE ──
            else
              Container(
                padding: message.type == MessageType.file
                    ? const EdgeInsets.all(10)
                    : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isMe ? const LinearGradient(
                    colors: [Color(0xFF378ADD), Color(0xFF185FA5)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ) : null,
                  color: isMe ? null : Colors.white,
                  border: isMe ? null
                      : Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMe ? 18 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 18),
                  ),
                  boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6, offset: const Offset(0, 2),
                  )],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (message.type == MessageType.text)
                      Text(message.content, style: TextStyle(
                        fontSize: 14, height: 1.4,
                        color: isMe ? Colors.white : const Color(0xFF1A1A1A),
                      )),

                    if (message.type == MessageType.file && !isImageMsg)
                      GestureDetector(
                        onTap: () => _openFile(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isMe ? Colors.white.withOpacity(0.15)
                                : const Color(0xFFF0F4FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: isMe ? Colors.white.withOpacity(0.2)
                                      : const Color(0xFFDDE8FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(_getFileIcon(message.fileName ?? ''),
                                    size: 20,
                                    color: isMe ? Colors.white : const Color(0xFF185FA5)),
                              ),
                              const SizedBox(width: 10),
                              Flexible(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(message.fileName ?? message.content,
                                    overflow: TextOverflow.ellipsis, maxLines: 1,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                                        color: isMe ? Colors.white : const Color(0xFF1A1A1A))),
                                  const SizedBox(height: 2),
                                  Text(_getFileExtension(message.fileName ?? ''),
                                    style: TextStyle(fontSize: 11,
                                        color: isMe ? Colors.white.withOpacity(0.65)
                                            : const Color(0xFF888780))),
                                ],
                              )),
                              const SizedBox(width: 8),
                              Icon(Icons.download_rounded, size: 18,
                                  color: isMe ? Colors.white.withOpacity(0.7)
                                      : const Color(0xFF378ADD)),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 4),
                    //  Heure + statut sur la même ligne
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatTime(message.timestamp),
                          style: TextStyle(fontSize: 10,
                              color: isMe ? Colors.white.withOpacity(0.6)
                                  : const Color(0xFFAAAAAA))),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          _buildStatus(),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}