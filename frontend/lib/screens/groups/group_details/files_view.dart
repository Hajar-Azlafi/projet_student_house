import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart' as fp;
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../models/group_model.dart';
import '../services/file_upload_service.dart';

class FilesView extends StatefulWidget {
  final GroupModel group;

  const FilesView({super.key, required this.group});

  @override
  State<FilesView> createState() => _FilesViewState();
}

class _FilesViewState extends State<FilesView> {
  final FileUploadService _uploadService = FileUploadService();
  List<SharedFileModel> files = [];
  bool isLoading = true;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    try {
      final data = await _uploadService.fetchFiles(widget.group.id);
      if (!mounted) return;
      setState(() {
        files = data;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickAndUpload() async {
    final result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.any,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final picked = result.files.first;
    if (picked.bytes == null) return;

    setState(() => isUploading = true);

    try {
      final uploaded = await _uploadService.uploadFile(
        groupId: widget.group.id,
        fileName: picked.name,
        fileBytes: picked.bytes!,
      );

      if (!mounted) return;
      setState(() {
        files.insert(0, uploaded);
        isUploading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isUploading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur upload: $e')));
    }
  }

  IconData _getIcon(FileType type) {
    switch (type) {
      case FileType.pdf:
        return Icons.picture_as_pdf;
      case FileType.image:
        return Icons.image;
      case FileType.doc:
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        files.isEmpty
            ? const Center(child: Text('Aucun fichier partagé'))
            : ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  return ListTile(
                    leading: Icon(_getIcon(file.fileType)),
                    title: Text(file.name),
                    subtitle: Text('${file.size} • ${file.uploadedBy}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: () => _onFileAction(file),
                    ),
                    onTap: () => _onFileAction(file),
                  );
                },
              ),
        if (isUploading) const Center(child: CircularProgressIndicator()),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: isUploading ? null : _pickAndUpload,
            child: const Icon(Icons.attach_file),
          ),
        ),
      ],
    );
  }

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: const Color(0xFFEFF6FF),
                      width: double.infinity,
                      height: 300,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF185FA5),
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFEFF6FF),
                    width: double.infinity,
                    height: 300,
                    child: const Center(
                      child: Icon(
                        Icons.broken_image_rounded,
                        color: Color(0xFF85B7EB),
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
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

  Future<void> _downloadFile(String url, String filename) async {
    try {
      final req = await html.HttpRequest.request(
        url,
        method: 'GET',
        responseType: 'blob',
      );
      final blob = req.response as html.Blob;
      final objectUrl = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement;
      anchor.href = objectUrl;
      anchor.download = filename.isNotEmpty ? filename : 'download';
      anchor.style.display = 'none';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(objectUrl);
    } catch (e) {
      // Fallback: open in new tab if download fails
      html.window.open(url, '_blank');
    }
  }

  void _onFileAction(SharedFileModel file) {
    if (file.url == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('URL introuvable')));
      return;
    }

    switch (file.fileType) {
      case FileType.image:
        _showImagePreview(file.url!);
        break;
      case FileType.pdf:
        _downloadFile(file.url!, file.name);
        break;
      default:
        html.window.open(file.url!, '_blank');
    }
  }
}
