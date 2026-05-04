import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../services/camp_service.dart';

class CreateCampScreen extends StatefulWidget {
  const CreateCampScreen({super.key});

  @override
  State<CreateCampScreen> createState() => _CreateCampScreenState();
}

class _CreateCampScreenState extends State<CreateCampScreen> {
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final seatsController = TextEditingController();

  String campType = "ATC";
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  bool loading = false;

  // --- Theme Colors ---
  static const kMilBackground = Color(0xFF1B1E1A);
  static const kMilGlass = Color(0xFF252A22);
  static const kMilAccent = Color(0xFF78866B);
  static const kMilWarning = Color(0xFFBF652F);

  // ... Logic (createCamp, pickStartDate, pickEndDate) remains identical ...

  Future<void> createCamp() async {
    setState(() => loading = true);
    try {
      await CampService.createCamp(
        title: titleController.text,
        type: campType,
        location: locationController.text,
        seats: int.parse(seatsController.text),
        startDate: startDate,
        endDate: endDate,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Deployment Authenticated")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Field Error: $e")));
    }
    setState(() => loading = false);
  }

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      builder: (context, child) => _darkDatePickerTheme(child!),
    );
    if (picked != null) setState(() => startDate = picked);
  }

  Future<void> pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime(2035),
      builder: (context, child) => _darkDatePickerTheme(child!),
    );
    if (picked != null) setState(() => endDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kMilBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("INITIALIZE DEPLOYMENT",
            style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Subtle Dust/Grain Texture
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: Image.network(
                "https://www.transparenttextures.com/patterns/dust.png",
                repeat: ImageRepeat.repeat,
                color: kMilAccent,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _glassFormContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("PRIMARY DATA"),
                        const SizedBox(height: 15),
                        _tacticalTextField(titleController, "CAMPAIGN TITLE",
                            Icons.military_tech),
                        const SizedBox(height: 20),
                        _tacticalTextField(locationController,
                            "GRID COORDINATES / LOCATION", Icons.map),
                        const SizedBox(height: 20),
                        _tacticalTextField(
                            seatsController, "PERSONNEL CAPACITY", Icons.groups,
                            isNumber: true),
                        const SizedBox(height: 25),
                        _buildSectionHeader("MISSION PARAMETERS"),
                        const SizedBox(height: 15),
                        _tacticalDropdown(),
                        const SizedBox(height: 20),
                        _dateRow("START DTG", startDate, pickStartDate),
                        const SizedBox(height: 15),
                        _dateRow("END DTG", endDate, pickEndDate),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildDeployButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Components ---

  Widget _glassFormContainer({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kMilGlass.withOpacity(0.4),
            border: Border.all(color: kMilAccent.withOpacity(0.15)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title,
        style: const TextStyle(
            color: kMilWarning,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1.5));
  }

  Widget _tacticalTextField(
      TextEditingController controller, String label, IconData icon,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: kMilAccent, size: 18),
        labelText: label,
        labelStyle: TextStyle(color: kMilAccent.withOpacity(0.5), fontSize: 12),
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: kMilAccent.withOpacity(0.2))),
        focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: kMilAccent)),
      ),
    );
  }

  Widget _tacticalDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: campType,
      dropdownColor: kMilBackground,
      style: const TextStyle(color: Colors.white),
      items: ["ATC", "CATC", "NIC", "TSC", "RDC"]
          .map((e) => DropdownMenuItem(
              value: e, child: Text(e, style: const TextStyle(fontSize: 14))))
          .toList(),
      onChanged: (val) => setState(() => campType = val!),
      decoration: InputDecoration(
        labelText: "CLASSIFICATION",
        labelStyle: TextStyle(color: kMilAccent.withOpacity(0.5), fontSize: 12),
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
    );
  }

  Widget _dateRow(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          border: Border.all(color: kMilAccent.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: kMilAccent.withOpacity(0.7), fontSize: 12)),
            Text(date.toString().split(" ")[0],
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildDeployButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: loading ? null : createCamp,
        style: ElevatedButton.styleFrom(
          backgroundColor: kMilAccent,
          foregroundColor: kMilBackground,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: loading
            ? const CircularProgressIndicator(color: kMilBackground)
            : const Text("AUTHORIZE DEPLOYMENT",
                style:
                    TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _darkDatePickerTheme(Widget child) {
    return Theme(
      data: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: kMilAccent,
          onPrimary: kMilBackground,
          surface: kMilGlass,
          onSurface: Colors.white,
        ),
        dialogTheme: const DialogThemeData(backgroundColor: kMilBackground),
      ),
      child: child,
    );
  }
}
