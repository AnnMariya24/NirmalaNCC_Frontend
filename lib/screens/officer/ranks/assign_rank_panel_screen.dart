// ignore_for_file: unnecessary_cast

import 'package:flutter/material.dart';
import '../../../services/rank_panel_service.dart';

class AssignRankPanelScreen extends StatefulWidget {
  const AssignRankPanelScreen({super.key});

  @override
  State<AssignRankPanelScreen> createState() => _AssignRankPanelScreenState();
}

class _AssignRankPanelScreenState extends State<AssignRankPanelScreen> {
  List availability = [];
  List cadets = [];

  // Key format: "rankId_slotIndex" -> Value: cadetId
  Map<String, int?> selectedAssignments = {};
  bool isBulkLC = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    setState(() => isLoading = true);
    try {
      const year = 2026;

      // Run both requests in parallel for better performance
      final results = await Future.wait([
        RankPanelService.fetchVacancies(year),
        RankPanelService.fetchCadets(),
      ]);

      // ignore: duplicate_ignore
      // ignore: unnecessary_cast
      final vData = results[0] as List;
      final cData = results[1] as List;

      if (vData.isEmpty && cData.isEmpty) {
        _showSnackBar("No data found for Year $year", Colors.orangeAccent);
      }

      // Sort Level (Level 8 SUO at Top)
      vData.sort((a, b) {
        final int levelA = a['level'] ?? 0;
        final int levelB = b['level'] ?? 0;
        return levelB.compareTo(levelA);
      });

      setState(() {
        availability = vData;
        cadets = cData;
      });
      // 🔍 DEBUG PRINTS
      print("VACANCIES DATA: $availability");
      print("CADETS DATA: $cadets");
    } catch (e) {
      // This is where your "Connection Error" was coming from
      debugPrint("Initialization Error: $e");
      _showSnackBar("API Connection Failed. Check Console.", Colors.redAccent);
    } finally {
      setState(() => isLoading = false);
    }
  }

  // 🔥 CORE LOGIC: Removes already selected cadets from other dropdowns
  List _getFilteredCadets(String currentKey) {
    // 1. If cadets list is empty, return empty immediately
    if (cadets.isEmpty) return [];

    // 2. Get IDs of cadets already assigned to OTHER positions
    final assignedIds = selectedAssignments.entries
        .where((e) => e.key != currentKey && e.value != null)
        .map((e) => e.value)
        .toList();

    // 3. Return only those who are not assigned yet
    return cadets.where((c) {
      final int cadetId = c['id'] ?? -1;
      return !assignedIds.contains(cadetId);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryDark = Color(0xFF0F172A);
    const Color cardDark = Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: primaryDark,
      appBar: AppBar(
        backgroundColor: primaryDark,
        elevation: 0,
        title: const Text("RANK ASSIGNMENT PANEL",
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent))
          : Column(
              children: [
                _buildHierarchyHeader(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: availability.length,
                    itemBuilder: (context, index) {
                      final rank = availability[index];
                      final String rankName =
                          rank['rank_name']?.toString().toUpperCase() ?? "";

                      // Handle Lance Corporal as a special Bulk Toggle at the end
                      if (rankName.contains("LANCE CORPORAL")) {
                        return _buildBulkLCToggle(rank, cardDark);
                      }

                      return _buildRankAccordion(rank, cardDark);
                    },
                  ),
                ),
                _buildConfirmButton(),
              ],
            ),
    );
  }

  Widget _buildRankAccordion(Map rank, Color cardColor) {
    final int slots = rank['vacancy'] ?? 0;
    final int rankId = rank['rank'] ?? 0;
    final String name = rank['rank_name'] ?? "Unknown";
    final int level = rank['level'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: level >= 8, // SUO and JUO start expanded
          leading: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: Colors.cyanAccent.withOpacity(0.1),
                shape: BoxShape.circle),
            child: Text("$level",
                style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
          title: Text(name,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white)),
          subtitle: Text("$slots Position(s)",
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
          children: List.generate(slots, (i) {
            String slotKey = "${rankId}_$i";
            final filteredList = _getFilteredCadets(slotKey);

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: DropdownButtonFormField<int>(
                dropdownColor: cardColor,
                initialValue: selectedAssignments[slotKey],
                decoration: InputDecoration(
                  labelText: "Assign Position ${i + 1}",
                  labelStyle:
                      const TextStyle(color: Colors.white38, fontSize: 12),
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.person_add_rounded,
                      color: Colors.cyanAccent, size: 18),
                ),
                items: filteredList.map((c) {
                  return DropdownMenuItem<int>(
                    value: c['id'], // Must match 'id' from Django
                    child: Text(
                      c['name'] ?? "Unknown", // Must match 'name' from Django
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
                onChanged: (val) =>
                    setState(() => selectedAssignments[slotKey] = val),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBulkLCToggle(Map rank, Color cardColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20, top: 10),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
      ),
      child: SwitchListTile(
        secondary:
            const Icon(Icons.group_add_rounded, color: Colors.cyanAccent),
        title: const Text("AUTO-ASSIGN LANCE CORPORALS",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        subtitle: const Text("All remaining cadets will be added to this rank.",
            style: TextStyle(fontSize: 10, color: Colors.white38)),
        value: isBulkLC,
        activeThumbColor: Colors.cyanAccent,
        onChanged: (val) => setState(() => isBulkLC = val),
      ),
    );
  }

  Widget _buildHierarchyHeader() {
    return const Padding(
      padding: EdgeInsets.all(20.0),
      child: Row(
        children: [
          Icon(Icons.format_list_numbered_rtl_rounded,
              color: Colors.white38, size: 16),
          SizedBox(width: 8),
          Text("HIERARCHY: HIGH TO LOW",
              style: TextStyle(
                  color: Colors.white38, fontSize: 10, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      child: SafeArea(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.cyanAccent,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 55),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () =>
              _showSnackBar("Panel Assigned Successfully", Colors.cyanAccent),
          child: const Text("CONFIRM RANK PANEL",
              style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ),
    );
  }

  void _showSnackBar(String msg, Color col) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.black)),
        backgroundColor: col,
        behavior: SnackBarBehavior.floating));
  }
}
