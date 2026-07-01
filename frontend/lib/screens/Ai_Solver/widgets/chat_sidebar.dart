import 'package:flutter/material.dart';

class ChatSidebar extends StatelessWidget {
  final String userName;
  final String userEmail;
  final List<dynamic> chatHistory;
  final int? currentChatId;
  final VoidCallback onStartNewChat;
  final Function(int) onLoadExistingChat;
  
  // Couleurs passées en paramètres pour rester 100% fidèle au code d'origine
  final Color primaryColor;
  final Color accentColor;
  final Color bgLight;

  const ChatSidebar({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.chatHistory,
    required this.currentChatId,
    required this.onStartNewChat,
    required this.onLoadExistingChat,
    required this.primaryColor,
    required this.accentColor,
    required this.bgLight,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // En-tête profil utilisateur d'origine
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: primaryColor),
            accountName: Text(userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            accountEmail: Text(userEmail, style: const TextStyle(color: Colors.white70)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.2),
              child: const Icon(Icons.smart_toy, color: Colors.white, size: 35),
            ),
          ),
          
          // Bouton d'initialisation d'un nouveau chat
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: bgLight,
                foregroundColor: primaryColor,
                elevation: 0,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text("Nouvelle discussion", style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: onStartNewChat,
            ),
          ),
          
          const Divider(indent: 12, endIndent: 12),
          
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 10, bottom: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Historique des discussions", 
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          
          // Liste défilante de l'historique de chat
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: chatHistory.length,
              itemBuilder: (context, index) {
                final chat = chatHistory[index];
                final bool isSelected = chat['id'] == currentChatId;

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? accentColor.withOpacity(0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    dense: true,
                    selected: isSelected,
                    leading: Icon(
                      isSelected ? Icons.chat_bubble_rounded : Icons.chat_bubble_outline_rounded,
                      size: 18,
                      color: isSelected ? accentColor : Colors.grey,
                    ),
                    title: Text(
                      chat['title'] ?? "Discussion",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? primaryColor : Colors.black87,
                      ),
                    ),
                    onTap: () => onLoadExistingChat(chat['id']),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}