import 'package:flutter/material.dart';
import '../../../services/attendance_service.dart';

class CadetAttendanceScreen extends StatefulWidget {
  const CadetAttendanceScreen({super.key});

  @override
  State<CadetAttendanceScreen> createState() => _CadetAttendanceScreenState();
}

class _CadetAttendanceScreenState extends State<CadetAttendanceScreen> {
  bool isLoading = true;

  double percentage = 0.0;
  int totalSessions = 0;
  String cadetName = "Cadet";

  List<dynamic> history = [];

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  // =========================================================
  // 🔹 LOAD DATA FROM SERVICE
  // =========================================================

  Future<void> _loadAttendance() async {
    setState(() => isLoading = true);

    try {
      final data = await AttendanceService.getMyAttendance();

      setState(() {
        cadetName = data["name"] ?? "Cadet";
        percentage = (data["percentage"] ?? 0).toDouble();
        totalSessions = data["total_sessions"] ?? 0;
        history = data["history"] ?? [];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showError(e.toString());
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // =========================================================
  // 🔹 UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final isGood = percentage >= 75;

    return Scaffold(
      backgroundColor: const Color(0xFF0F171B),
      appBar: AppBar(
        title: Text(
          "$cadetName Attendance",
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            )
          : RefreshIndicator(
              onRefresh: _loadAttendance,
              color: Colors.cyanAccent,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSummaryCard(isGood),
                    const SizedBox(height: 20),
                    _buildHistoryTitle(),
                    const SizedBox(height: 10),
                    _buildHistoryList(),
                  ],
                ),
              ),
            ),
    );
  }

  // =========================================================
  // 🔹 SUMMARY CARD
  // =========================================================

  Widget _buildSummaryCard(bool isGood) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: percentage / 100,
                  strokeWidth: 10,
                  backgroundColor: Colors.white10,
                  color: isGood ? Colors.greenAccent : Colors.orangeAccent,
                ),
              ),
              Column(
                children: [
                  Text(
                    "${percentage.toStringAsFixed(1)}%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Attendance",
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            isGood ? "ELIGIBLE FOR CERTIFICATION" : "LOW ATTENDANCE WARNING",
            style: TextStyle(
              color: isGood ? Colors.greenAccent : Colors.redAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoBox("Sessions", "$totalSessions"),
              _infoBox("Status", isGood ? "Good" : "Risk"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  // =========================================================
  // 🔹 HISTORY TITLE
  // =========================================================

  Widget _buildHistoryTitle() {
    return const Row(
      children: [
        Icon(Icons.history, color: Colors.cyanAccent),
        SizedBox(width: 10),
        Text(
          "Attendance History",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // 🔹 HISTORY LIST
  // =========================================================

  Widget _buildHistoryList() {
    if (history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 50),
        child: Text(
          "No attendance records found",
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];

        final isPresent = (item["status"] ?? "").toLowerCase() == "present";

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              Icon(
                isPresent ? Icons.check_circle : Icons.cancel,
                color: isPresent ? Colors.greenAccent : Colors.redAccent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item["activity_name"] ?? "Activity",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      item["date"] ?? "",
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
              Text(
                (item["status"] ?? "").toUpperCase(),
                style: TextStyle(
                  color: isPresent ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
