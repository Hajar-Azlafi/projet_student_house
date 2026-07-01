import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart' as fp;
import '../../models/group_model.dart';
import '../../controllers/group_controller.dart';
import '../../services/file_upload_service.dart';
import '../../services/typing_service.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/message_input.dart';
import 'widgets/typing_indicator.dart';


class ChatView extends StatefulWidget {
  final GroupModel group;

  const ChatView({super.key, required this.group});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with WidgetsBindingObserver {
  final GroupController _groupController = GroupController();
  final FileUploadService _uploadService = FileUploadService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _controller = TextEditingController();

  List<MessageModel> messages = [];
  bool isLoading = true;
  bool isUploading = false;

  //  Typing indicator
  String? _typingUserName;
  Timer? _typingTimer;
  late TypingService _typingService;

  // Polling
  Timer? _pollTimer;
  Timer? _typingPollTimer;
  // String? _currentUserId;

  static const _imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  bool _isImageFile(String n) =>
      _imageExtensions.contains(n.split('.').last.toLowerCase());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _typingService = TypingService(groupId: widget.group.id);
    _init();
  }

  Future<void> _init() async {
    // _currentUserId = (await AuthService.getCurrentUserId())?.toString();
    await _loadMessages();
    if (kIsWeb) {
      _startPolling();
      _startTypingPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _typingPollTimer?.cancel();
    _typingTimer?.cancel();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  //  Notification quand l'app est en arrière-plan
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _stopPolling();
    if (state == AppLifecycleState.resumed) _startPolling();
  }

  void _startPolling() {
    _pollTimer ??=
        Timer.periodic(const Duration(seconds: 5), (_) => _pollMessages());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _startTypingPolling() {
    //  Désactivé temporairement — trop de charge sur le serveur mono-thread
    // _typingPollTimer ??= Timer.periodic(
    //   const Duration(seconds: 3),
    //   (_) => _pollTyping(),
    // );
  }

  Future<void> _pollMessages() async {
    try {
      final data = await _groupController.fetchMessages(widget.group.id);
      if (!mounted) return;
      final hadNew = data.length > messages.length;
      setState(() => messages = data);
      if (hadNew) {
        _scrollToBottom();
        //  Notification si la page n'est pas visible (autre tab ouvert)
        _showInAppNotification(data.last);
      
      }
    } catch (_) {}
  }



  void _showInAppNotification(MessageModel msg) {
    if (msg.isCurrentUser) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.notifications_rounded,
                color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${msg.senderName}: ${msg.type == MessageType.text ? msg.content : "📎 Fichier"}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF185FA5),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  Future<void> _loadMessages() async {
    try {
      final data = await _groupController.fetchMessages(widget.group.id);
      if (!mounted) return;
      setState(() {
        messages = data;
        isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  

  //  Notifie Laravel que l'utilisateur tape
  void _onTypingChanged(bool isTyping) {
    _typingTimer?.cancel();
    _typingService.setTyping(isTyping);
    if (isTyping) {
      // Arrête automatiquement après 4s sans frappe
      _typingTimer = Timer(const Duration(seconds: 4), () {
        _typingService.setTyping(false);
      });
    }
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    final text = _controller.text;
    _typingService.setTyping(false);

    // Message local optimiste avec statut "sending"
    final tempMsg = MessageModel(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'me',
      senderName: 'You',
      content: text,
      timestamp: DateTime.now(),
      isCurrentUser: true,
      status: MessageStatus.sending, 
    );

    setState(() => messages.add(tempMsg));
    _controller.clear();
    _scrollToBottom();

    _groupController
        .sendMessage(groupId: widget.group.id, content: text, type: 'text')
        .then((saved) {
      if (!mounted) return;
      setState(() {
        final idx = messages.indexWhere((m) => m.id == tempMsg.id);
        if (idx != -1)
          messages[idx] = saved.copyWith(status: MessageStatus.sent);
      });

    }).catchError((e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    });
  }

  Future<void> _pickAndSendFile() async {
    final result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.any,
      withData: true,
      allowMultiple: false,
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
      final msgType = _isImageFile(picked.name) ? 'image' : 'file';
      final savedMessage = await _groupController.sendMessage(
        groupId: widget.group.id,
        content: picked.name,
        type: msgType,
        fileName: picked.name,
        fileId: uploaded.id,
      );
      if (!mounted) return;
      setState(() {
        messages.add(savedMessage);
        isUploading = false;
      });
      _scrollToBottom();


     
    } catch (e) {
      if (!mounted) return;
      setState(() => isUploading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur upload: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: messages.length,
                      itemBuilder: (_, i) => ChatBubble(message: messages[i]),
                    ),
                    if (isUploading)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF185FA5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2)),
                                SizedBox(width: 10),
                                Text('Envoi en cours...',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),

        // Indicateur de saisie
        if (_typingUserName != null)
          TypingIndicator(userName: _typingUserName!),

        MessageInput(
          controller: _controller,
          onSend: _sendMessage,
          onAttach: _pickAndSendFile,
          onTypingChanged: _onTypingChanged, 
        ),
      ],
    );
  }
}
