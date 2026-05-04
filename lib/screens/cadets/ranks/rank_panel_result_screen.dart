import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Add to pubspec.yaml
import '../../../services/rank_panel_service.dart';

class RankPanelHierarchyScreen extends StatefulWidget {
  const RankPanelHierarchyScreen({super.key});

  @override
  State<RankPanelHierarchyScreen> createState() =>
      _RankPanelHierarchyScreenState();
}

class _RankPanelHierarchyScreenState extends State<RankPanelHierarchyScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> hierarchyData = [];
  final int currentYear = 2026;

  @override
  void initState() {
    super.initState();
    loadHierarchy();
  }

  Future<void> loadHierarchy() async {
    setState(() => isLoading = true);
    try {
      // 1. Fetch both Vacancies (Structure) and Panels (People) simultaneously
      final results = await Future.wait([
        RankPanelService.fetchVacancies(currentYear),
        RankPanelService.fetchRankPanel(currentYear),
      ]);

      final List vacancies = results[0];
      final List panels = results[1];

      // 2. Map and Group by Level
      // We create a temporary list to hold the merged data
      List<Map<String, dynamic>> tempHierarchy = [];

      for (var v in vacancies) {
        // Get rank details from the vacancy object
        // Note: Adjust 'rank_name'/'rank_id' based on your Serializer fields
        String rankName = v['rank_name'] ?? "Unknown";
        int rankId = v['rank_id'] ?? v['rank'];
        int level = v['level'] ?? 5;
        int totalSlots = v['vacancy'];

        // Filter panels to find cadets who were promoted to THIS specific rank
        List<String> promotedCadets = panels
            .where((p) => p['rank'] == rankId)
            .map((p) => p['cadet_name'].toString())
            .toList();

        tempHierarchy.add({
          "rank": rankName,
          "level": level,
          "vacancy": totalSlots,
          "filled": promotedCadets,
        });
      }

      // 3. Sort by level (1 is Top, 5 is Bottom)
      tempHierarchy.sort((a, b) => a['level'].compareTo(b['level']));

      setState(() {
        hierarchyData = tempHierarchy;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Hierarchy Load Error: $e");
      setState(() {
        hierarchyData = [];
        isLoading = false;
      });

      // Optional: Show a snackbar if the backend fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load Rank Panel for $currentYear")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern off-white/grey
      appBar: AppBar(
        title: Text("Unit Chain of Command",
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        actions: [
          IconButton(
              onPressed: loadHierarchy,
              icon: const Icon(Icons.refresh_rounded, color: Colors.blue))
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : hierarchyData.isEmpty
              ? _buildEmptyState()
              : _buildModernTree(),
    );
  }

  Widget _buildModernTree() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          // HEADER SECTION
          _buildUnitHeader(),
          const SizedBox(height: 40),

          // THE HIERARCHY
          for (int l = 1; l <= 5; l++) ...[
            _buildLevelRow(l),
            if (l < 5 && _hasDataBelow(l)) _buildTreeConnector(),
          ],

          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildUnitHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C), // Deep Navy
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: NetworkImage(
              'https://www.transparenttextures.com/patterns/carbon-fibre.png'),
          opacity: 0.1,
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFFFD700), // Gold
            child:
                Icon(Icons.military_tech, color: Color(0xFF1E1E2C), size: 35),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("RANK PANEL RESULT",
                  style: GoogleFonts.inter(
                      color: Colors.white70, fontSize: 12, letterSpacing: 1.5)),
              Text("Session $currentYear",
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelRow(int level) {
    final levelRanks = hierarchyData.where((r) => r['level'] == level).toList();
    if (levelRanks.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 20,
        children: levelRanks.expand((rankData) {
          return List.generate(rankData['vacancy'], (index) {
            String? holder = (index < rankData['filled'].length)
                ? rankData['filled'][index]
                : null;
            return _buildRankCard(rankData['rank'], holder);
          });
        }).toList(),
      ),
    );
  }

  Widget _buildRankCard(String rank, String? name) {
    bool isFilled = name != null;
    return Container(
      width: 100,
      decoration: BoxDecoration(
        color: isFilled ? Colors.white : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isFilled ? Colors.blue.shade200 : Colors.grey.shade300,
            width: 1.5),
        boxShadow: [
          if (isFilled)
            BoxShadow(
                color: Colors.blue.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          // Rank Label (Badge style)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: isFilled ? const Color(0xFF2563EB) : Colors.grey.shade400,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14), topRight: Radius.circular(14)),
            ),
            child: Text(
              rank,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800),
            ),
          ),
          // Holder Name
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              name ?? "VACANT",
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isFilled ? FontWeight.w600 : FontWeight.w400,
                color:
                    isFilled ? const Color(0xFF1E293B) : Colors.grey.shade500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreeConnector() {
    return Column(
      children: [
        Container(
          height: 20,
          width: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.grey.shade400, Colors.blue.shade400],
            ),
          ),
        ),
        const Icon(Icons.keyboard_arrow_down_rounded,
            size: 16, color: Colors.blue),
      ],
    );
  }

  bool _hasDataBelow(int level) => hierarchyData.any((r) => r['level'] > level);

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_edu_rounded, size: 100, color: Colors.grey),
          const SizedBox(height: 20),
          Text("Rank Panel Not Released",
              style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700)),
          const Text("Please check back later for current year updates."),
        ],
      ),
    );
  }
}
