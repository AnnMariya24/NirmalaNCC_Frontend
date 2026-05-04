import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart'; // Add to pubspec.yaml

class PollResultsScreen extends StatefulWidget {
  final int pollId;
  const PollResultsScreen({super.key, required this.pollId});

  @override
  State<PollResultsScreen> createState() => _PollResultsScreenState();
}

class _PollResultsScreenState extends State<PollResultsScreen> {
  Map<String, dynamic>? results;
  bool loading = true;
  Timer? refreshTimer;

  // Modern Dark Palette
  static const Color bgColor = Color(0xFF0F172A);
  static const Color cardColor = Color(0xFF1E293B);
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const baseUrl = "https://nirmalancc-backend.onrender.com/api";

  @override
  void initState() {
    super.initState();
    loadResults();
    refreshTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => loadResults());
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadResults() async {
    try {
      // final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/officer/poll/results/${widget.pollId}/"),
        // headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (!mounted) return;
        setState(() {
          results = data;
          loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching results: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Live Analytics",
            style: GoogleFonts.inter(
                fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          _buildLiveIndicator(),
          const SizedBox(width: 15),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: accentBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 30),
                  Text(
                    "POLL BREAKDOWN",
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ...results!["results"]
                      .map<Widget>((opt) => _buildResultTile(opt))
                      .toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildLiveIndicator() {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.greenAccent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.greenAccent, blurRadius: 4, spreadRadius: 1)
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text("LIVE",
            style: GoogleFonts.inter(
                color: Colors.greenAccent,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            results!["question"],
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.people_outline, color: textSecondary, size: 18),
              const SizedBox(width: 8),
              Text(
                "${results!["total_votes"]} Total Responses",
                style: GoogleFonts.inter(color: textSecondary, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultTile(dynamic option) {
    final double percentage = option["percentage"].toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  option["option"],
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                "${percentage.toStringAsFixed(1)}%",
                style: GoogleFonts.inter(
                    color: accentBlue, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 12,
              backgroundColor: bgColor,
              valueColor: const AlwaysStoppedAnimation<Color>(accentBlue),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${option["votes"]} votes",
            style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
