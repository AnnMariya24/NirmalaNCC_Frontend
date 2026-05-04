import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/pollfeedback_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  String _selectedCategory = 'General';
  bool _isSending = false;

  final List<String> _categories = [
    'General',
    'Training',
    'Logistics',
    'Camps',
    'Other'
  ];

  // Colors matching your current theme
  static const Color bgColor = Color(0xFF0F172A);
  static const Color cardColor = Color(0xFF1E293B);
  static const Color accentBlue = Color(0xFF38BDF8);

  Future<void> _submitFeedback() async {
    // 1. Validation: Ensure message isn't empty
    final String message = _feedbackController.text.trim();
    final String subject = _selectedCategory; // The value from your Dropdown

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter some feedback"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      // 2. ACTUAL API CALL: Replace the simulated delay with your Service
      await EngagementService.submitFeedback(subject, message);

      if (!mounted) return;

      // 3. Success: Close the screen and show confirmation
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Feedback sent to Unit HQ successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // 4. Error Handling: Stop loading and show error
      if (!mounted) return;
      setState(() => _isSending = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Submit Feedback",
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("How can we improve?",
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Your feedback goes directly to your Unit Officer.",
                style: GoogleFonts.inter(color: Colors.white60, fontSize: 14)),
            const SizedBox(height: 30),

            // Category Dropdown
            Text("CATEGORY",
                style: GoogleFonts.inter(
                    color: accentBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  dropdownColor: cardColor,
                  style: const TextStyle(color: Colors.white),
                  items: _categories.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val!),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Message Box
            Text("YOUR MESSAGE",
                style: GoogleFonts.inter(
                    color: accentBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _feedbackController,
              maxLines: 6,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: cardColor,
                hintText: "Enter details here...",
                hintStyle: const TextStyle(color: Colors.white24),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: accentBlue)),
              ),
            ),
            const SizedBox(height: 30),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isSending ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentBlue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: _isSending
                    ? const CircularProgressIndicator(color: bgColor)
                    : const Text("SEND FEEDBACK",
                        style: TextStyle(
                            color: bgColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
