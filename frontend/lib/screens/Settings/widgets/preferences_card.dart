import 'package:flutter/material.dart';

class PreferencesCard extends StatelessWidget {
  final bool darkMode;
  final ValueChanged<bool> onDarkChanged;
  final Color primaryIndigo;
  final Color textDark;

  const PreferencesCard({
    super.key,
    
    required this.darkMode,
  
    required this.onDarkChanged,
    required this.primaryIndigo,
    required this.textDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, indent: 56),
        SwitchListTile(
          value: darkMode,
          title: Text("Interface mode sombre", style: TextStyle(color: textDark, fontSize: 14, fontWeight: FontWeight.w600)),
          secondary: Icon(Icons.dark_mode_outlined, color: primaryIndigo),
          activeColor: primaryIndigo,
          onChanged: onDarkChanged,
        ),
      ],
    );
  }
}