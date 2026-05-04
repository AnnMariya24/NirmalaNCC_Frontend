import 'package:flutter/material.dart';

class DeclarationStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const DeclarationStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<DeclarationStep> createState() => _DeclarationStepState();
}

class _DeclarationStepState extends State<DeclarationStep> {
  // Tactical Palette
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  bool accepted = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant DeclarationStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;
    accepted = data["declaration_accepted"] ?? false;
    setState(() {});
  }

  void _collectAndSendData() {
    widget.onSaved({
      "declaration_accepted": accepted,
    });
  }

  void _saveStep() {
    if (!accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("CRITICAL: AUTHORIZATION REQUIRED TO PROCEED"),
        ),
      );
      return;
    }
    _collectAndSendData();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        children: [
          _buildSectionHeader("FINAL AUTHORIZATION"),
          const SizedBox(height: 20),

          // Tactical Declaration Box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              border: Border.all(color: desertSand.withOpacity(0.3), width: 1),
              borderRadius: BorderRadius.zero, // Sharp edges
            ),
            child: Column(
              children: [
                const Icon(Icons.gavel, color: tacticalOrange, size: 30),
                const SizedBox(height: 15),
                Text(
                  "I hereby declare that the information provided by me in this application is true and correct to the best of my knowledge. I understand that any false information may lead to immediate rejection, revocation of credentials, or disciplinary action as per NCC regulations.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Authorization Toggle
          Theme(
            data: ThemeData(unselectedWidgetColor: Colors.white24),
            child: CheckboxListTile(
              value: accepted,
              activeColor: tacticalOrange,
              checkColor: Colors.black,
              onChanged: (val) {
                setState(() {
                  accepted = val ?? false;
                });
                _collectAndSendData();
              },
              title: const Text(
                "I ATTEST TO THE ACCURACY OF THIS DOSSIER",
                style: TextStyle(
                  color: desertSand,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),

          const SizedBox(height: 40),

          // Final Submission Button
          SizedBox(
            height: 60,
            child: ElevatedButton(
              onPressed: _saveStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: accepted ? tacticalOrange : Colors.white10,
                foregroundColor: accepted ? Colors.black : Colors.white24,
                shape: const BeveledRectangleBorder(),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "CONFIRM & TRANSMIT DATA",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                  if (accepted) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.send_rounded, size: 18),
                  ]
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: tacticalOrange),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: desertSand,
          ),
        ),
      ],
    );
  }
}
