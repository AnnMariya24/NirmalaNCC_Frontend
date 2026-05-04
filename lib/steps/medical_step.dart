import 'package:flutter/material.dart';

class MedicalStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const MedicalStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<MedicalStep> createState() => _MedicalStepState();
}

class _MedicalStepState extends State<MedicalStep> {
  // Tactical Palette
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);
  

  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final chestNormalController = TextEditingController();
  final chestExpandedController = TextEditingController();
  final medicalConditionsController = TextEditingController();

  bool medicallyFit = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant MedicalStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    heightController.text = data["height_cm"]?.toString() ?? "";
    weightController.text = data["weight_kg"]?.toString() ?? "";
    chestNormalController.text = data["chest_normal_cm"]?.toString() ?? "";
    chestExpandedController.text = data["chest_expanded_cm"]?.toString() ?? "";
    medicalConditionsController.text = data["medical_conditions"] ?? "";
    medicallyFit = data["medically_fit"] ?? true;

    setState(() {});
  }

  @override
  void dispose() {
    heightController.dispose();
    weightController.dispose();
    chestNormalController.dispose();
    chestExpandedController.dispose();
    medicalConditionsController.dispose();
    super.dispose();
  }

  void _saveStep() {
    if (!widget.formKey.currentState!.validate()) return;

    double? normal = double.tryParse(chestNormalController.text);
    double? expanded = double.tryParse(chestExpandedController.text);

    if (normal != null && expanded != null && expanded < normal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("EXPANSION ERROR: EXPANDED CHEST MUST EXCEED NORMAL"),
        ),
      );
      return;
    }

    widget.onSaved({
      "height_cm": double.parse(heightController.text),
      "weight_kg": double.parse(weightController.text),
      "chest_normal_cm": chestNormalController.text.isEmpty
          ? null
          : double.parse(chestNormalController.text),
      "chest_expanded_cm": chestExpandedController.text.isEmpty
          ? null
          : double.parse(chestExpandedController.text),
      "medical_conditions": medicalConditionsController.text.isEmpty
          ? null
          : medicalConditionsController.text,
      "medically_fit": medicallyFit,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        children: [
          _buildSectionHeader("BIOMETRIC MEASUREMENTS"),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                  child: _buildDecimalField(heightController, "Height",
                      suffix: "CM")),
              const SizedBox(width: 15),
              Expanded(
                  child: _buildDecimalField(weightController, "Weight",
                      suffix: "KG")),
            ],
          ),
          const SizedBox(height: 25),
          _buildSectionHeader("THORACIC EXPANSION"),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                  child: _buildDecimalField(chestNormalController, "Normal",
                      suffix: "CM", requiredField: false)),
              const SizedBox(width: 15),
              Expanded(
                  child: _buildDecimalField(chestExpandedController, "Expanded",
                      suffix: "CM", requiredField: false)),
            ],
          ),
          const SizedBox(height: 30),
          _buildSectionHeader("MEDICAL DISCLOSURE"),
          const SizedBox(height: 20),
          TextFormField(
            controller: medicalConditionsController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration("MEDICAL CONDITIONS (OPTIONAL)"),
          ),
          const SizedBox(height: 20),
          Container(
            color: Colors.white.withOpacity(0.03),
            child: SwitchListTile(
              value: medicallyFit,
              activeColor: tacticalOrange,
              title: const Text(
                "FITNESS STATUS: READY FOR DEPLOYMENT",
                style: TextStyle(
                    color: desertSand,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1),
              ),
              subtitle: Text(
                medicallyFit
                    ? "PERSONNEL DECLARED MEDICALLY FIT"
                    : "PERSONNEL MEDICALLY UNFIT",
                style: TextStyle(
                    color: medicallyFit ? Colors.green : Colors.red,
                    fontSize: 10),
              ),
              onChanged: (value) => setState(() => medicallyFit = value),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: _saveStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: tacticalOrange,
                foregroundColor: Colors.black,
                shape: const BeveledRectangleBorder(),
                elevation: 0,
              ),
              child: const Text("FINALIZE MEDICAL RECORD",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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
        Text(title.toUpperCase(),
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: desertSand)),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, {String? suffix}) {
    return InputDecoration(
      labelText: label.toUpperCase(),
      suffixText: suffix,
      suffixStyle: const TextStyle(
          color: tacticalOrange, fontWeight: FontWeight.bold, fontSize: 12),
      labelStyle: const TextStyle(
          color: Colors.white38, fontSize: 11, letterSpacing: 1),
      filled: true,
      fillColor: Colors.white.withOpacity(0.03),
      enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white12),
          borderRadius: BorderRadius.zero),
      focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero),
      errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
    );
  }

  Widget _buildDecimalField(TextEditingController controller, String label,
      {String? suffix, bool requiredField = true}) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: _inputDecoration(label, suffix: suffix),
      validator: (value) {
        if (requiredField && (value == null || value.isEmpty))
          return "REQUIRED";
        if (value != null && value.isNotEmpty && double.tryParse(value) == null)
          return "INVALID VAL";
        return null;
      },
    );
  }
}
