import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// Importations des sous-widgets modulaires isolés
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_sidebar.dart'; 

class IASolverScreen extends StatefulWidget {
  const IASolverScreen({super.key});

  @override
  State<IASolverScreen> createState() => _IASolverScreenState();
}

class _IASolverScreenState extends State<IASolverScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  String _userName = "Chargement...";
  String _userEmail = "...";
  List<dynamic> _chatHistory = [];
  int? _currentChatId;

  final Color primaryColor = const Color(0xFF1E3A8A);
  final Color accentColor = const Color(0xFF3B82F6);
  final Color bgLight = const Color(0xFFF9FAFB);
  final Color aiBubbleColor = const Color(0xFFF3F4F6);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialData() async {
    try {
      final profile = await ApiService.getUserProfile();
      _loadHistoryOnly();
      setState(() {
        _userName = profile['name'] ?? "Étudiant";
        _userEmail = profile['email'] ?? "Master RSI";
      });
    } catch (e) {
      setState(() => _userName = "Erreur Profil");
    }
  }

  void _loadHistoryOnly() async {
    try {
      final history = await ApiService.getChatHistory();
      setState(() => _chatHistory = history);
    } catch (e) {
      print("Erreur historique: $e");
    }
  }

  //  Rapatriement direct de la liste des messages officiels depuis la BDD Laravel
  void _syncMessagesWithBackend(int chatId) async {
    try {
      final backendMessages = await ApiService.getChatMessages(chatId);
      setState(() {
        _messages = List<Map<String, String>>.from(backendMessages.map((m) => {
              "role": m['role'].toString(),
              "text": m['text'].toString(),
            }));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de synchroniser la discussion")),
      );
    } finally {
      _scrollToBottom();
    }
  }

  void _loadExistingChat(int chatId) async {
    setState(() {
      _isLoading = true;
      _currentChatId = chatId;
      _messages = [];
    });
    Navigator.pop(context); // Ferme la sidebar

    _syncMessagesWithBackend(chatId);
    setState(() => _isLoading = false);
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

  // PASSAGE D'ARGUMENTS DYNAMIQUES ICI
  void _askAI(int userId) async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    try {
      // 1. On envoie la payload brute au serveur avec l'userId réel extrait
      final responseData = await ApiService.askAI(prompt, userId, chatId: _currentChatId);
      final officielChatId = responseData['chat_id'];

      setState(() {
        _currentChatId = officielChatId;
      });

      // 2. On tire (Pull) les messages officiels mis à jour par Laravel (User + AI)
      _syncMessagesWithBackend(officielChatId);
      
      // 3. On rafraîchit le tiroir de l'historique des sessions
      _loadHistoryOnly();
    } catch (e) {
      setState(() {
        _messages.add({
          "role": "ai",
          "text": " Erreur de communication avec le cluster local."
        });
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _startNewChat() {
    setState(() {
      _messages = [];
      _currentChatId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Extraction de la session de navigation passée par le Dashboard
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final int userId = args?['id'] ?? 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      drawer: ChatSidebar(
        userName: _userName,
        userEmail: _userEmail,
        chatHistory: _chatHistory,
        currentChatId: _currentChatId,
        onStartNewChat: () {
          _startNewChat();
          Navigator.pop(context); 
        },
        onLoadExistingChat: _loadExistingChat,
        primaryColor: primaryColor,
        accentColor: accentColor,
        bgLight: bgLight,
      ),
      
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context), // Retour unifié au Dashboard
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Assistant IA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            Text("Problem Solver intelligent", style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        centerTitle: false,
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.history_rounded, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: "Historique",
            ),
          ),
          IconButton(
            icon: const Icon(Icons.note_add_outlined, color: Colors.white),
            onPressed: _startNewChat,
            tooltip: "Nouvelle discussion",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty ? _buildWelcomeHeader() : _buildChatList(),
          ),
          if (_isLoading)
            LinearProgressIndicator(color: accentColor, backgroundColor: bgLight),
          ChatInputBar(
            controller: _controller,
            // PASSAGE D'ARGUMENT : Envoi de l'ID au déclencheur de l'IA
            onSend: () => _askAI(userId),
            primaryColor: primaryColor,
            accentColor: accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: accentColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.auto_awesome_rounded, size: 50, color: accentColor),
            ),
            const SizedBox(height: 20),
            Text("RSI Solver - Student House", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Pose tes questions ici. Notre assistant IA est là pour t'aider à trouver des solutions !",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        return ChatBubble(
          message: _messages[index],
          primaryColor: primaryColor,
          aiBubbleColor: aiBubbleColor,
        );
      },
    );
  }
}