import 'package:flutter/material.dart';

class AcademicStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const AcademicStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<AcademicStep> createState() => _AcademicStepState();
}

class _AcademicStepState extends State<AcademicStep> {
  // Tactical Palette
  static const Color gunMetal = Color(0xFF1B1F1C);
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  final admissionController = TextEditingController();
  final universityRegController = TextEditingController();
  final courseController = TextEditingController();
  final departmentController = TextEditingController();
  final yearController = TextEditingController();

  int? selectedSemester;
  final semesters = List.generate(10, (i) => i + 1);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant AcademicStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    admissionController.text = data["admission_number"] ?? "";
    universityRegController.text = data["university_register_number"] ?? "";
    courseController.text = data["course"] ?? "";
    departmentController.text = data["department"] ?? "";
    selectedSemester = data["semester"];
    yearController.text = data["year_of_joining"]?.toString() ?? "";

    setState(() {});
  }

  @override
  void dispose() {
    admissionController.dispose();
    universityRegController.dispose();
    courseController.dispose();
    departmentController.dispose();
    yearController.dispose();
    super.dispose();
  }

  void _collectAndSendData() {
    widget.onSaved({
      "admission_number": admissionController.text.trim(),
      "university_register_number": universityRegController.text.trim(),
      "course": courseController.text.trim(),
      "department": departmentController.text.trim(),
      "semester": selectedSemester,
      "year_of_joining": int.tryParse(yearController.text.trim()),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("INSTITUTIONAL CREDENTIALS"),
            const SizedBox(height: 25),
            _buildTextField(
              admissionController,
              "Admission ID / Roll Number",
              icon: Icons.fingerprint,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              universityRegController,
              "University Register Number",
              icon: Icons.app_registration,
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("PROGRAM OF STUDY"),
            const SizedBox(height: 25),
            _buildTextField(
              courseController,
              "Designated Course (e.g., BCA, BSc)",
              icon: Icons.school,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              departmentController,
              "Department / Faculty",
              icon: Icons.account_tree_outlined,
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildSemesterDropdown()),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildTextField(
                    yearController,
                    "Year of Joining",
                    keyboard: TextInputType.number,
                    icon: Icons.calendar_today,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "REQUIRED";
                      int? year = int.tryParse(value);
                      if (year == null ||
                          year < 2000 ||
                          year > DateTime.now().year) {
                        return "INVALID YEAR";
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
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

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      style:
          const TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 1),
      cursorColor: tacticalOrange,
      decoration: InputDecoration(
        prefixIcon:
            icon != null ? Icon(icon, color: tacticalOrange, size: 20) : null,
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
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
      ),
      validator: validator ??
          (value) => (value == null || value.isEmpty) ? "REQUIRED" : null,
      onChanged: (_) => _collectAndSendData(),
    );
  }

  Widget _buildSemesterDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedSemester,
      dropdownColor: gunMetal,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: "CURRENT SEMESTER",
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
      ),
      items: semesters
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text("PHASE 0$e", style: const TextStyle(fontSize: 13)),
              ))
          .toList(),
      onChanged: (val) {
        setState(() => selectedSemester = val);
        _collectAndSendData();
      },
      validator: (value) => value == null ? "REQUIRED" : null,
    );
  }
}
