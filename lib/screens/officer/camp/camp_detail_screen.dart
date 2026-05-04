import 'package:flutter/material.dart';
import 'dart:ui';
import 'edit_camp_screen.dart';
import 'manage_camp_cadets_screen.dart';

class CampDetailScreen extends StatelessWidget {
  final Map camp;

  const CampDetailScreen({
    super.key,
    required this.camp,
  });

  // --- Tactical Theme Colors ---
  static const kMilBackground = Color(0xFF1B1E1A);
  static const kMilGlass = Color(0xFF252A22);
  static const kMilAccent = Color(0xFF78866B);
  static const kMilWarning = Color(0xFFBF652F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kMilBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("MISSION BRIEFING",
            style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Texture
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

          SingleChildScrollView(
            child: Column(
              children: [
                _buildHeaderVisual(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildDetailCard(),
                      const SizedBox(height: 25),
                      _buildActionButton(
                        context,
                        label: "MODIFY DEPLOYMENT",
                        icon: Icons.edit_document,
                        color: kMilAccent,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => EditCampScreen(camp: camp)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildActionButton(
                        context,
                        label: "PERSONNEL MANIFEST",
                        icon: Icons.shield_outlined,
                        color: Colors.blueGrey,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  ManageCampCadetsScreen(camp: camp)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderVisual() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kMilGlass,
        border: Border(bottom: BorderSide(color: kMilAccent, width: 2)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.radar_rounded,
              size: 100, color: kMilAccent.withOpacity(0.1)),
          Positioned(
            bottom: 20,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("STATUS: ACTIVE",
                    style: TextStyle(
                        color: kMilAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1)),
                Text(camp["title"].toString().toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailCard() {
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
          child: Column(
            children: [
              _dataRow("CLASSIFICATION", camp["camp_type"]),
              _dataRow("LOCATION/GRID", camp["location"]),
              _dataRow("COMMENCE DTG", camp["start_date"]),
              _dataRow("CEASE DTG", camp["end_date"]),
              _dataRow("TOTAL CAPACITY", "${camp["total_seats"]} PERSONNEL",
                  isLast: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dataRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: kMilWarning,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, letterSpacing: 0.5)),
              Icon(Icons.chevron_right,
                  color: kMilAccent.withOpacity(0.3), size: 16),
            ],
          ),
          if (!isLast) ...[
            const SizedBox(height: 12),
            Divider(color: kMilAccent.withOpacity(0.1), height: 1),
          ]
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: Colors.white,
          side: BorderSide(color: color.withOpacity(0.5)),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          elevation: 0,
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 20, color: color),
        label: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, letterSpacing: 1.5)),
      ),
    );
  }
}
