import 'package:flutter/material.dart';

class IdentityStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const IdentityStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<IdentityStep> createState() => _IdentityStepState();
}

class _IdentityStepState extends State<IdentityStep> {
  // Tactical Palette
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  final aadhaarController = TextEditingController();
  final panController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant IdentityStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    aadhaarController.text = data["aadhaar_number"] ?? "";
    panController.text = data["pan_number"] ?? "";

    setState(() {});
  }

  @override
  void dispose() {
    aadhaarController.dispose();
    panController.dispose();
    super.dispose();
  }

  void _collectAndSendData() {
    widget.onSaved({
      "aadhaar_number": aadhaarController.text.trim(),
      "pan_number": panController.text.trim().isEmpty
          ? null
          : panController.text.trim().toUpperCase(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("SECURE IDENTITY VERIFICATION"),
          const SizedBox(height: 25),
          _buildTextField(
            controller: aadhaarController,
            label: "Aadhaar Number (12-Digit)",
            keyboard: TextInputType.number,
            icon: Icons.fingerprint,
            maxLength: 12,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "AADHAAR IS REQUIRED";
              }
              if (!RegExp(r'^[0-9]{12}$').hasMatch(value)) {
                return "ENTER VALID 12 DIGIT AADHAAR";
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: panController,
            label: "PAN Number (Optional)",
            icon: Icons.badge_outlined,
            maxLength: 10,
            validator: (value) {
              if (value == null || value.isEmpty) return null;
              if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$')
                  .hasMatch(value.toUpperCase())) {
                return "ENTER VALID PAN (ABCDE1234F)";
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          const Text(
            "NOTE: Ensure data matches official government records.",
            style: TextStyle(
              color: Colors.white24,
              fontSize: 10,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.5,
            ),
          ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int? maxLength,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLength: maxLength,
      style: const TextStyle(
          color: Colors.white, fontSize: 14, letterSpacing: 1.5),
      cursorColor: tacticalOrange,
      decoration: InputDecoration(
        counterStyle: const TextStyle(color: Colors.white24, fontSize: 10),
        prefixIcon: Icon(icon, color: tacticalOrange, size: 20),
        labelText: label.toUpperCase(),
        labelStyle: const TextStyle(
            color: Colors.white38, fontSize: 11, letterSpacing: 1),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white12),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero,
        ),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.zero,
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.zero,
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
      ),
      validator: validator ??
          (value) => (value == null || value.isEmpty) ? "REQUIRED" : null,
      onChanged: (_) => _collectAndSendData(),
    );
  }
}
