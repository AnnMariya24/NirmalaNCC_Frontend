import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../services/camp_service.dart';

class EditCampScreen extends StatefulWidget {
  final Map camp;

  const EditCampScreen({
    super.key,
    required this.camp,
  });

  @override
  State<EditCampScreen> createState() => _EditCampScreenState();
}

class _EditCampScreenState extends State<EditCampScreen> {
  late TextEditingController titleController;
  late TextEditingController locationController;
  late TextEditingController seatsController;

  late DateTime startDate;
  late DateTime endDate;

  bool loading = false;

  // --- Theme Colors ---
  static const kMilBackground = Color(0xFF1B1E1A);
  static const kMilGlass = Color(0xFF252A22);
  static const kMilAccent = Color(0xFF78866B);
  static const kMilWarning = Color(0xFFBF652F);

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.camp["title"] ?? "");
    locationController =
        TextEditingController(text: widget.camp["location"] ?? "");
    seatsController =
        TextEditingController(text: widget.camp["total_seats"].toString());
    startDate = DateTime.parse(widget.camp["start_date"]);
    endDate = DateTime.parse(widget.camp["end_date"]);
  }

  Future<void> updateCamp() async {
    setState(() => loading = true);
    try {
      await CampService.updateCamp(
        id: widget.camp["id"],
        title: titleController.text,
        location: locationController.text,
        seats: int.parse(seatsController.text),
        startDate: startDate,
        endDate: endDate,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Deployment Modified and Verified")));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Field Update Failure")));
    }
    setState(() => loading = false);
  }

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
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
        title: const Text("MODIFY DEPLOYMENT",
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
                        _buildSectionHeader("AMEND CORE DATA"),
                        const SizedBox(height: 15),
                        _tacticalTextField(titleController, "CAMPAIGN TITLE",
                            Icons.military_tech),
                        const SizedBox(height: 20),
                        _tacticalTextField(
                            locationController, "GRID COORDINATES", Icons.map),
                        const SizedBox(height: 20),
                        _tacticalTextField(
                            seatsController, "PERSONNEL LIMIT", Icons.groups,
                            isNumber: true),
                        const SizedBox(height: 25),
                        _buildSectionHeader("TIME FRAME ADJUSTMENT"),
                        const SizedBox(height: 15),
                        _dateRow("COMMENCE DTG", startDate, pickStartDate),
                        const SizedBox(height: 15),
                        _dateRow("CEASE DTG", endDate, pickEndDate),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildUpdateButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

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
            fontSize: 11,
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
                    color: kMilAccent.withOpacity(0.7), fontSize: 11)),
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

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: loading ? null : updateCamp,
        style: ElevatedButton.styleFrom(
          backgroundColor: kMilAccent,
          foregroundColor: kMilBackground,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: loading
            ? const CircularProgressIndicator(color: kMilBackground)
            : const Text("RE-AUTHORIZE DEPLOYMENT",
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
        ), dialogTheme: const DialogThemeData(backgroundColor: kMilBackground),
      ),
      child: child,
    );
  }
}
