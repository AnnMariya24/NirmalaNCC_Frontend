import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PersonalStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const PersonalStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<PersonalStep> createState() => _PersonalStepState();
}

class _PersonalStepState extends State<PersonalStep> {
  // Military Color Palette
  static const Color gunMetal = Color(0xFF1B1F1C);
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  final dobController = TextEditingController();
  final addressController = TextEditingController();
  final districtController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  final religionController = TextEditingController();
  final casteController = TextEditingController();
  final identificationController = TextEditingController();
  final parentNameController = TextEditingController();
  final emergencyNameController = TextEditingController();
  final emergencyNumberController = TextEditingController();

  String? selectedGender;
  final genders = ["MALE", "FEMALE", "OTHER"];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant PersonalStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    dobController.text = data["date_of_birth"] ?? "";
    selectedGender = data["gender"];
    addressController.text = data["address"] ?? "";
    districtController.text = data["district"] ?? "";
    stateController.text = data["state"] ?? "";
    pincodeController.text = data["pincode"] ?? "";
    religionController.text = data["religion"] ?? "";
    casteController.text = data["caste"] ?? "";
    identificationController.text = data["identification_mark"] ?? "";
    parentNameController.text = data["parent_name"] ?? "";
    emergencyNameController.text = data["emergency_contact_name"] ?? "";
    emergencyNumberController.text = data["emergency_contact_number"] ?? "";

    setState(() {});
  }

  void _collectAndSendData() {
    widget.onSaved({
      "date_of_birth": dobController.text.trim(),
      "gender": selectedGender,
      "address": addressController.text.trim(),
      "district": districtController.text.trim(),
      "state": stateController.text.trim(),
      "pincode": pincodeController.text.trim(),
      "religion": religionController.text.trim(),
      "caste": casteController.text.trim(),
      "identification_mark": identificationController.text.trim(),
      "parent_name": parentNameController.text.trim(),
      "emergency_contact_name": emergencyNameController.text.trim(),
      "emergency_contact_number": emergencyNumberController.text.trim(),
    });
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: tacticalOrange,
              onPrimary: Colors.black,
              surface: gunMetal,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      dobController.text = DateFormat("yyyy-MM-dd").format(picked);
      _collectAndSendData();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("IDENTITY & VITAL DATA"),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildDateField()),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildDropdown(
                    label: "Gender",
                    value: selectedGender,
                    items: genders,
                    onChanged: (val) {
                      setState(() => selectedGender = val);
                      _collectAndSendData();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTextField(
                identificationController, "Identification Mark (Scars/Moles)"),
            const SizedBox(height: 30),
            _buildSectionHeader("COMMUNICATION ADDRESS"),
            const SizedBox(height: 20),
            _buildTextField(addressController, "Full Residential Address",
                maxLines: 2),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(districtController, "District")),
                const SizedBox(width: 15),
                Expanded(child: _buildTextField(stateController, "State")),
              ],
            ),
            const SizedBox(height: 15),
            _buildTextField(
              pincodeController,
              "Postal Pincode",
              keyboard: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return "REQUIRED";
                if (!RegExp(r'^[0-9]{6}$').hasMatch(value))
                  return "INVALID PINCODE";
                return null;
              },
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("CULTURAL & FAMILY"),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(religionController, "Religion")),
                const SizedBox(width: 15),
                Expanded(child: _buildTextField(casteController, "Caste")),
              ],
            ),
            const SizedBox(height: 15),
            _buildTextField(parentNameController, "Name of Parent / Guardian"),
            const SizedBox(height: 30),
            _buildSectionHeader("EMERGENCY PROTOCOL"),
            const SizedBox(height: 20),
            _buildTextField(emergencyNameController, "Emergency Contact Name"),
            const SizedBox(height: 15),
            _buildTextField(
              emergencyNumberController,
              "Emergency Contact Number",
              keyboard: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) return "REQUIRED";
                if (!RegExp(r'^[0-9]{10}$').hasMatch(value))
                  return "10 DIGITS REQUIRED";
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          color: tacticalOrange,
        ),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 14,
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
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      cursorColor: tacticalOrange,
      decoration: InputDecoration(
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
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
      validator: validator ??
          (value) => (value == null || value.isEmpty) ? "REQUIRED" : null,
      onChanged: (_) => _collectAndSendData(),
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
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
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
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? "REQUIRED" : null,
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: dobController,
      readOnly: true,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: "DATE OF BIRTH",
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
        suffixIcon:
            const Icon(Icons.calendar_today, color: tacticalOrange, size: 18),
      ),
      onTap: _pickDate,
      validator: (value) =>
          (value == null || value.isEmpty) ? "REQUIRED" : null,
    );
  }
}
