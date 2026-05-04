import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CadetCoreStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>, File?) onSaved;
  final Map<String, dynamic>? initialData;

  const CadetCoreStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<CadetCoreStep> createState() => _CadetCoreStepState();
}

class _CadetCoreStepState extends State<CadetCoreStep> {
  // Military Color Palette
  static const Color gunMetal = Color(0xFF1B1F1C);
  static const Color oliveDrab = Color(0xFF4B5320);
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  final cadetNumber = TextEditingController();
  final trainingYear = TextEditingController();
  final previousInstitution = TextEditingController();
  final previousCertificate = TextEditingController();

  String? selectedWing;
  String? selectedDivision;
  String? selectedBloodGroup;

  bool previouslyInNcc = false;
  File? selectedImage;

  final picker = ImagePicker();

  final wings = ["ARMY", "NAVY", "AIR"];
  final divisions = ["SD", "SW", "JD", "JW"];
  final bloodGroups = ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    cadetNumber.text = data["cadet_number"] ?? "";
    trainingYear.text = data["training_year"]?.toString() ?? "";
    selectedWing = data["wing"];
    selectedDivision = data["division"];
    selectedBloodGroup = data["blood_group"];
    previouslyInNcc = data["previously_in_ncc"] ?? false;
    previousInstitution.text = data["previous_ncc_institution"] ?? "";
    previousCertificate.text = data["previous_ncc_certificate"] ?? "";

    if (data["profile_photo"] != null) {
      selectedImage = File(data["profile_photo"]);
    }
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: gunMetal,
        colorScheme: ColorScheme.fromSeed(
          seedColor: oliveDrab,
          primary: tacticalOrange,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Form(
          key: widget.formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            children: [
              /// PROFILE PHOTO - "Tactical ID" Style
              Center(
                child: GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: tacticalOrange, width: 2),
                      shape: BoxShape.rectangle, // Boxy look for military feel
                      image: selectedImage != null
                          ? DecorationImage(
                              image: FileImage(selectedImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color: Colors.black,
                    ),
                    child: selectedImage == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined,
                                  color: tacticalOrange),
                              SizedBox(height: 4),
                              Text("UPLOAD PHOTO",
                                  style: TextStyle(
                                      fontSize: 10, color: tacticalOrange)),
                            ],
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              _buildTextField(
                controller: cadetNumber,
                label: "CADET NUMBER",
                icon: Icons.badge,
              ),
              const SizedBox(height: 20),

              _buildTextField(
                controller: trainingYear,
                label: "TRAINING YEAR(hint:2024[for 2024 admissions])",
                icon: Icons.calendar_today,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      label: "WING",
                      value: selectedWing,
                      items: wings,
                      onChanged: (val) => setState(() => selectedWing = val),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDropdown(
                      label: "DIV",
                      value: selectedDivision,
                      items: divisions,
                      onChanged: (val) =>
                          setState(() => selectedDivision = val),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildDropdown(
                label: "BLOOD GROUP",
                value: selectedBloodGroup,
                items: bloodGroups,
                onChanged: (val) => setState(() => selectedBloodGroup = val),
              ),

              const SizedBox(height: 20),

              /// TACTICAL SWITCH
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(
                      color: const Color.fromARGB(160, 193, 190, 190)),
                ),
                child: SwitchListTile(
                  activeThumbColor: const Color.fromARGB(255, 238, 236, 233),
                  title: const Text(
                    "PREVIOUS SERVICE / NCC",
                    style: TextStyle(letterSpacing: 1.2, color: Colors.white),
                  ),
                  value: previouslyInNcc,
                  onChanged: (val) => setState(() => previouslyInNcc = val),
                ),
              ),

              if (previouslyInNcc) ...[
                const SizedBox(height: 20),
                _buildTextField(
                  controller: previousInstitution,
                  label: "PREVIOUS INSTITUTION",
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: previousCertificate,
                  label: "CERTIFICATE EARNED",
                ),
              ],

              const SizedBox(height: 40),

              /// ACTION BUTTON
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tacticalOrange,
                    foregroundColor: Colors.black,
                    shape:
                        const BeveledRectangleBorder(), // Sharp technical look
                    elevation: 5,
                  ),
                  onPressed: () {
                    if (widget.formKey.currentState!.validate()) {
                      widget.onSaved({
                        "cadet_number": cadetNumber.text,
                        "training_year": trainingYear.text,
                        "wing": selectedWing,
                        "division": selectedDivision,
                        "blood_group": selectedBloodGroup,
                        "previously_in_ncc": previouslyInNcc,
                        "previous_ncc_institution":
                            previouslyInNcc ? previousInstitution.text : null,
                        "previous_ncc_certificate":
                            previouslyInNcc ? previousCertificate.text : null,
                      }, selectedImage);
                    }
                  },
                  child: const Text(
                    "SUBMIT CORE DATA",
                    style: TextStyle(letterSpacing: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, letterSpacing: 1),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: desertSand) : null,
        labelText: label.toUpperCase(),
        labelStyle: const TextStyle(color: desertSand, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero,
        ),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
          borderRadius: BorderRadius.zero,
        ),
      ),
      validator: (value) => value == null || value.isEmpty ? "REQUIRED" : null,
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: gunMetal,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        labelStyle: const TextStyle(color: desertSand, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero,
        ),
      ),
      items: items
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? "REQUIRED" : null,
    );
  }
}
