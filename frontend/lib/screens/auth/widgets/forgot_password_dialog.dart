import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class ForgotPasswordDialog extends StatefulWidget {
  final ApiService apiService;

  const ForgotPasswordDialog({super.key, required this.apiService});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final TextEditingController resetEmailCtrl = TextEditingController();
  final TextEditingController tokenCtrl = TextEditingController();
  final TextEditingController newPasswordCtrl = TextEditingController();
  final TextEditingController confirmPasswordCtrl = TextEditingController();

  int dialogStep = 1; 
  bool isDialogLoading = false;
  String dialogError = "";
  String debugTokenInfo = "";

  @override
  void dispose() {
    resetEmailCtrl.dispose();
    tokenCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.lock_reset, color: Color.fromARGB(255, 60, 142, 209)),
          const SizedBox(width: 10),
          Text(
            dialogStep == 1 ? "Récupération" : "Nouveau mot de passe",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dialogError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(dialogError, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),

            // ─── ÉTAPE 1 : DEMANDE DE TOKEN ───
            if (dialogStep == 1) ...[
              const Text(
                "Saisis ton e-mail pour recevoir ton code de vérification à 6 caractères.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: resetEmailCtrl,
                decoration: InputDecoration(
                  hintText: "Email associé à votre compte",
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],

            // ─── ÉTAPE 2 : NOUVEAU MOT DE PASSE ───
            if (dialogStep == 2) ...[
              if (debugTokenInfo.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    debugTokenInfo,
                    style: TextStyle(color: Colors.amber[900], fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              const Text(
                "Saisis le code reçu et ton nouveau mot de passe.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: tokenCtrl,
                decoration: InputDecoration(
                  hintText: "Code à 6 caractères (Ex: A5B9X2)",
                  prefixIcon: const Icon(Icons.pin),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPasswordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "Nouveau mot de passe",
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPasswordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "Confirmer le mot de passe",
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isDialogLoading ? null : () => Navigator.pop(context),
          child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 60, 142, 209),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: isDialogLoading ? null : _processStep,
          child: isDialogLoading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(dialogStep == 1 ? "Envoyer le code" : "Valider", style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _processStep() async {
    setState(() {
      isDialogLoading = true;
      dialogError = "";
    });

    try {
      if (dialogStep == 1) {
        if (resetEmailCtrl.text.trim().isEmpty) {
          throw Exception("L'e-mail est obligatoire.");
        }

        final res = await widget.apiService.requestPasswordReset(resetEmailCtrl.text.trim());

        setState(() {
          dialogStep = 2;
          if (res != null && res['debug_code'] != null) {
            debugTokenInfo = "Mode RSI Debug : Ton code est ${res['debug_code']}";
          }
        });
      } else {
        if (tokenCtrl.text.trim().isEmpty || newPasswordCtrl.text.isEmpty) {
          throw Exception("Tous les champs sont obligatoires.");
        }
        if (newPasswordCtrl.text != confirmPasswordCtrl.text) {
          throw Exception("Les mots de passe ne correspondent pas.");
        }

        await widget.apiService.confirmPasswordReset(
          resetEmailCtrl.text.trim(),
          tokenCtrl.text.trim(),
          newPasswordCtrl.text,
          confirmPasswordCtrl.text,
        );

        if (!mounted) return;
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mot de passe modified ! Connecte-toi. "), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      setState(() {
        dialogError = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => isDialogLoading = false);
    }
  }
}