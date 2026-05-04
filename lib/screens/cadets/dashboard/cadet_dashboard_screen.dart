import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ncc_app/QRcode/cadet_scanner_page.dart';
import 'package:ncc_app/screens/cadets/attendance/cadet_attendance_screen.dart';
import 'package:ncc_app/screens/cadets/polls/poll_vote_screen.dart';
import 'package:ncc_app/screens/cadets/reports/report_upload_screen.dart';
import 'package:ncc_app/screens/cadets/uniform/uniorm_request_screen.dart';
import 'package:ncc_app/services/dashboard_service.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../notifications/notification_screen.dart';
import '../ai/ai_assistant_screen.dart';
import '../polls/feedback_screen.dart';
import '../ranks/rank_panel_result_screen.dart';
import '../studymaterials/cadet_material_screen.dart';

import '../camps/cadet_camp_list_screen.dart';

import '../../../models/dashboard_model.dart';

class CadetDashboard extends StatefulWidget {
  const CadetDashboard({super.key});

  @override
  State<CadetDashboard> createState() => _CadetDashboardState();
}

class _CadetDashboardState extends State<CadetDashboard> {
  // --- 1. STATE VARIABLES ---
  DashboardModel? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  // --- 2. DATA FETCHING LOGIC ---
  Future<void> _fetchDashboardData() async {
    try {
      // Replace this with your actual Service call:
      final data = await DashboardService.fetchDashboard();

      // Simulating a delay for the network request
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        profile = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading dashboard: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0A120E);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          _buildBackgroundGlow(),
          SafeArea(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 15),
                        _buildHeader(context),
                        const SizedBox(height: 25),
                        _buildHeroSection(), // This now has access to 'profile'
                        const SizedBox(height: 20),
                        _buildQuickStatsRow(),
                        const SizedBox(height: 35),
                        _buildSectionLabel("TACTICAL OPERATIONS"),
                        _buildMainGrid(context),
                        const SizedBox(height: 30),
                        _buildAIAssistantCard(context),
                        const SizedBox(height: 40),
                        _buildFeedbackTile(context), // <--- Add this here
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // --- 3. UPDATED HERO SECTION ---
  Widget _buildHeroSection() {
    final String? imageUrl = profile?.profilePhoto;
    final String cadetName = profile?.name ?? "CADET NAME";
    final String regNo = profile?.cadetNumber ?? "REGIMENT NO";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2A24),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white10,
            foregroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                ? NetworkImage(imageUrl)
                : null,
            child: const Icon(
              Icons.person,
              color: Colors.white24,
              size: 40,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cadetName.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  regNo,
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5),
                ),
                const Text("Nirmala College Unit",
                    style: TextStyle(color: Colors.white38, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- REMAINING HELPER METHODS ---
  // (Header, Grid, Stats, etc. stay inside the _CadetDashboardState class)

  Widget _buildHeader(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("WELCOME BACK, CADET",
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold)),
            Text("Stand at Ease.",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900)),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                themeProvider.themeMode == ThemeMode.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: const Color(0xFFD4AF37),
              ),
              onPressed: () {
                themeProvider.toggleTheme(); // This triggers the rebuild
              },
            ),
            IconButton(
              icon: const Icon(Icons.power_settings_new,
                  color: Colors.redAccent, size: 22),
              onPressed: () => _showLogoutDialog(context),
            ),
          ],
        )
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B2A24),
        title: const Text("TERMINATE SESSION?",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => context.go('/login'),
            child: const Text("LOGOUT"),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    final String attendance = "${profile?.attendancePercentage ?? '0'}%";
    final String camps = (profile?.campCount ?? 0).toString().padLeft(2, '0');
    final String alerts =
        (profile?.notificationCount ?? 0).toString().padLeft(2, '0');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statItem("ATTENDANCE", attendance, Colors.greenAccent),
        _statItem("CAMPS", camps, Colors.orangeAccent),
        // Wrap the ALERTS card with a GestureDetector
        GestureDetector(
          onTap: () {
            // This navigates to the detailed list of notifications
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationScreen()),
            );
          },
          child: _statItem("ALERTS", alerts, const Color(0xFFD4AF37)),
        ),
      ],
    );
  }

  Widget _buildMainGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 15,
      crossAxisSpacing: 15,
      childAspectRatio: 0.9,
      children: [
        _gridTile(Icons.qr_code_scanner, "Scan Attendance", Colors.blueAccent,
            () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CadetScannerPage()));
        }),
        _gridTile(Icons.assignment_ind, "View Profile", Colors.white70,
            () => context.push('/profile')),
        _gridTile(Icons.inventory_2, "Uniform Req", Colors.orangeAccent, () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CadetStoreScreen()));
        }),
        _gridTile(Icons.terrain, "Camp Enroll", Colors.greenAccent, () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CadetCampListScreen()));
        }),
        _gridTile(Icons.military_tech, "Rank Panel", const Color(0xFFD4AF37),
            () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const RankPanelHierarchyScreen()));
        }),
        _gridTile(Icons.bar_chart, "Attendance", Colors.cyanAccent, () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CadetAttendanceScreen()));
        }),
        _gridTile(Icons.menu_book, "Study Mat.", Colors.tealAccent, () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const CadetMaterialScreen()));
        }),
        _gridTile(Icons.upload_file, "Reports", Colors.indigoAccent, () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const ReportUploadScreen()));
        }),
        _gridTile(Icons.how_to_vote, "Officer Polls", Colors.pinkAccent, () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const PollVoteScreen()));
        }),
      ],
    );
  }

  Widget _buildAIAssistantCard(BuildContext context) {
    // Add context parameter
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NccAiAssistantScreen()),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Gold/Brass theme for the "Military Elite" look
          color: const Color(0xFFD4AF37).withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.1)),
        ),
        child: Row(
          children: [
            const Icon(Icons.smart_toy, color: Color(0xFFD4AF37), size: 30),
            const SizedBox(width: 15),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("NCC AI ASSISTANT",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  Text("Ask about C-Certificate or Drill.",
                      style: TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.2), size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2)));

  Widget _statItem(String label, String value, Color color) => Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
          // ignore: deprecated_member_use
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(15)),
      child: Column(children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.w900)),
        Text(label,
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 8,
                fontWeight: FontWeight.bold)),
      ]));
  Widget _buildFeedbackTile(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (context) => const FeedbackScreen())),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.feedback_rounded,
                  color: Colors.orangeAccent, size: 28),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Give Feedback",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Help us improve your unit experience",
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _gridTile(
          IconData icon, String title, Color color, VoidCallback onTap) =>
      InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
                color: const Color(0xFF1B2A24).withOpacity(0.5),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.05))),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 9,
                      fontWeight: FontWeight.bold)),
            ]),
          ));

  Widget _buildBackgroundGlow() => Container(
      decoration: const BoxDecoration(
          gradient: RadialGradient(
              center: Alignment.topLeft,
              radius: 1.2,
              colors: [Color(0xFF1B2A24), Color(0xFF0A120E)])));
}
