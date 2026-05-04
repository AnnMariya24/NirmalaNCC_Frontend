import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../services/camp_service.dart';
import 'create_camp_screen.dart';
import 'camp_detail_screen.dart';

class CampListScreen extends StatefulWidget {
  const CampListScreen({super.key});

  @override
  State<CampListScreen> createState() => _CampListScreenState();
}

class _CampListScreenState extends State<CampListScreen> {
  List camps = [];
  bool loading = false;

  // ... Logic (loadCamps & deleteCamp) remains identical ...

  Future<void> loadCamps() async {
    setState(() => loading = true);
    try {
      final data = await CampService.fetchCamps();
      if (!mounted) return;
      setState(() {
        camps = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Deployment Load Failed")));
    }
    setState(() => loading = false);
  }

  Future<void> deleteCamp(int id) async {
    try {
      setState(() {
        camps.removeWhere((camp) => camp["id"] == id);
      });
      await CampService.deleteCamp(id);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Operation Terminated")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Termination Failed")));
      loadCamps();
    }
  }

  @override
  void initState() {
    super.initState();
    loadCamps();
  }

  @override
  Widget build(BuildContext context) {
    // Military Color Palette
    const kMilBackground =
        Color(0xFF1B1E1A); // Dark, desaturated OD Green/Black
    const kMilGlass = Color(0xFF252A22); // Slightly lighter OD Green for glass
    const kMilAccent = Color(0xFF78866B); // Desaturated Olive Drab
    const kMilWarning = Color(0xFFBF652F); // Burnt Orange for metadata/warnings

    return Scaffold(
      backgroundColor: kMilBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("CAMP DEPLOYMENT LIST",
            style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: _buildMilFab(kMilAccent),
      body: Stack(
        children: [
          // Background: Ghosted Camo Pattern Layer
          Positioned.fill(
            child: Opacity(
              opacity: 0.03, // Extremely subtle
              child: Image.network(
                "https://www.transparenttextures.com/patterns/dust.png", // Texture simulating grain/dirt
                color: kMilAccent,
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),

          // Subtle Tactical Glows (Desaturated)
          Positioned(
              top: 0,
              left: -50,
              child: _buildGlow(kMilAccent.withOpacity(0.08))),
          Positioned(
              bottom: 0,
              right: -50,
              child: _buildGlow(kMilWarning.withOpacity(0.05))),

          loading
              ? const Center(
                  child: CircularProgressIndicator(color: kMilAccent))
              : camps.isEmpty
                  ? _buildEmptyState(kMilAccent)
                  : RefreshIndicator(
                      color: kMilAccent,
                      backgroundColor: kMilGlass,
                      onRefresh: loadCamps,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 120, 16, 100),
                        itemCount: camps.length,
                        itemBuilder: (context, index) {
                          final camp = camps[index];
                          return _buildCampTacticalCard(
                              camp, kMilGlass, kMilAccent, kMilWarning);
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildGlow(Color color) {
    return Container(
      height: 400,
      width: 400,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 150, spreadRadius: 100)
          ]),
    );
  }

  Widget _buildMilFab(Color accent) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
              color: accent.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: FloatingActionButton(
        backgroundColor: accent,
        foregroundColor: const Color(0xFF1B1E1A),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero), // Rigid, square shape
        onPressed: () {
          Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateCampScreen()))
              .then((_) => loadCamps());
        },
        child: const Icon(Icons.add_box_outlined,
            size: 30), // Tactical styled icon
      ),
    );
  }

  Widget _buildEmptyState(Color accent) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.gpp_bad_outlined,
              size: 80, color: accent.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text("NO ACTIVE DEPLOYMENTS",
              style: TextStyle(
                  color: accent.withOpacity(0.4),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildCampTacticalCard(Map<String, dynamic> camp, Color glassColor,
      Color accent, Color warning) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4), // Rigid, slightly rounded edges
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: glassColor.withOpacity(0.4), // Darker OD Green glass
              border: Border.all(
                  color: accent.withOpacity(0.1)), // Subtle green border
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CampDetailScreen(camp: camp)),
                );
              },
              child: Row(
                children: [
                  // Tactical ID Section (Rigid Box)
                  Container(
                    height: 50, width: 50,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.05),
                      border: Border.all(color: accent.withOpacity(0.2)),
                    ),
                    child: Icon(Icons.grid_view_rounded,
                        color: accent,
                        size: 28), // "Grid Coordinate" style icon
                  ),
                  const SizedBox(width: 16),

                  // Deployment Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          camp["title"]
                              .toUpperCase(), // All Caps for military style
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            // Camp Type (Burned Orange Warning Color)
                            Text(
                              camp["camp_type"].toUpperCase(),
                              style: TextStyle(
                                  color: warning,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              " // DTG: ${camp["start_date"]}", // Military "Date Time Group" labeling
                              style: TextStyle(
                                  color: accent.withOpacity(0.6), fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Delete Action (Subdued Red)
                  IconButton(
                    icon: Icon(Icons.close_sharp,
                        color: const Color(0xFFAC5D5D)
                            .withOpacity(0.6)), // Subdued red/close icon
                    onPressed: () => deleteCamp(camp["id"]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
