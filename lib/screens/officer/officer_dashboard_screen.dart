import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:ncc_app/screens/officer/reports/report_list_screen.dart';
import '../notifications/notification_screen.dart';
import 'activity/activity_management_screen.dart';
import 'feedbackpoll/create_poll_screen.dart';
import 'feedbackpoll/officer_feedback_screen.dart';
import 'notices/create_notice_screen.dart';
import 'pages/cadet_management_screen.dart';
import '../../services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'pages/attendance_screen.dart';
import 'camp/camp_list_screen.dart';
import 'ranks/rank_panel_management_screen.dart';
import 'study_materials/officer_material_screen.dart';
import 'uniformitems/logistics_command_screen.dart';

import '../../services/officer_service.dart';

class OfficerDashboardScreen extends StatefulWidget {
  const OfficerDashboardScreen({super.key});

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  // Logic remains untouched
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final data = await OfficerService.fetchStats();
      if (mounted) {
        setState(() {
          _stats = data;
        });
      }
    } catch (e) {
      print("UI ERROR: $e");
    } finally {
      // This runs NO MATTER WHAT, stopping the spinner
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Helper to extract values safely from the API response
  String _getStatValue(String key, {String defaultValue = "0"}) {
    if (_stats.containsKey(key) && _stats[key] != null) {
      return _stats[key].toString();
    }
    return defaultValue;
  }

  Future<void> logout() async {
    await AuthService.logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A120E), // Deeper midnight green
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: const Color(0xFF0A120E).withValues()),
          ),
        ),
        title: const Text(
          "COMMAND CENTER",
          style: TextStyle(
              fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 18),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                  icon: const Icon(Icons.notifications_none_rounded,
                      color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationScreen(),
                      ),
                    );
                  }),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                ),
              )
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background decorative glow
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD4AF37).withOpacity(0.05),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 120, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 30),
                _sectionHeader("Strategic Overview"),
                const SizedBox(height: 16),
                // --- DYNAMIC STAT GRID ---
                _isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: Color(0xFFD4AF37)))
                    : _buildStatGrid(),
                const SizedBox(height: 32),
                _sectionHeader("Operations"),
                const SizedBox(height: 16),
                _buildActionGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1B2A24),
            const Color(0xFF1B2A24).withOpacity(0.6),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.1),
              shape: BoxShape.circle,
              border:
                  Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
            ),
            child: const Icon(Icons.military_tech_rounded,
                color: Color(0xFFD4AF37), size: 40),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("RANK: SENIOR OFFICER",
                    style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
                Text("Welcome Back,",
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                Text("LIEUTANANT",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid() {
    // Assuming your backend returns keys like 'total_cadets', 'attendance_percentage', and 'active_events'
    // Adjust the keys below to match your actual Django/Backend response body
    return Row(
      children: [
        Expanded(
          child: _statCard(
            "3-YR STRENGTH",
            _getStatValue('total_cadets'),
            Icons.trending_up_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard("FEEDBACKS", _getStatValue('new_feedbacks'),
              Icons.chat_bubble_outline_rounded),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard("REPORTS", _getStatValue('total_reports'),
              Icons.assignment_late_outlined),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2A24).withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFD4AF37).withOpacity(0.7), size: 20),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _actionCard(
            "Cadet Management",
            Icons.manage_accounts_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CadetManagementScreen()))),
        _actionCard(
            "Attendance Tracking",
            Icons.verified_user_rounded,
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AttendanceScreen()))),
        _actionCard(
            "Training Activities",
            Icons.fitness_center_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ActivityManagementScreen()))),
        _actionCard(
            "Camp Logistics",
            Icons.campaign,
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CampListScreen()))),
        _actionCard(
            "Broadcast Notice",
            Icons.podcasts_rounded,
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateNoticeScreen()))),
        // NEW: Feedback Management
        _actionCard(
            "Cadet Feedback",
            Icons.feedback_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OfficerFeedbackScreen()))),

        // NEW: Poll System
        _actionCard(
            "Create Poll",
            Icons.poll_rounded,
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreatePollScreen()))),
        // NEW: Rank System
        _actionCard(
            "Manage Rank Panel",
            Icons.poll_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const RankPanelManagementScreen()))),

        // ✅ NEW: UNIFORM LOGISTICS CARD
        _actionCard(
            "Uniform Logistics",
            Icons.inventory_2_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const InventoryManagementScreen()))),

        _actionCard(
            "Study Materials",
            Icons.inventory_2_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OfficerMaterialScreen()))),
        _actionCard(
            "Cadet Reports",
            Icons.inventory_2_rounded,
            () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OfficerReportListScreen()))),

        _actionCard(
            "Terminate Session", Icons.power_settings_new_rounded, logout,
            isDestructive: true),
      ],
    );
  }

  Widget _actionCard(String title, IconData icon, VoidCallback onTap,
      {bool isDestructive = false}) {
    final color = isDestructive ? Colors.redAccent : const Color(0xFFD4AF37);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1B2A24),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 28),
            ),
            Text(
              title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
