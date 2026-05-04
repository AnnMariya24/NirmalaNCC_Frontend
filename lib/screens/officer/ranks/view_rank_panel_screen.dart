import 'package:flutter/material.dart';
import '../../../services/rank_panel_service.dart';

class ViewRankPanelScreen extends StatefulWidget {
  const ViewRankPanelScreen({super.key});

  @override
  State<ViewRankPanelScreen> createState() => _ViewRankPanelScreenState();
}

class _ViewRankPanelScreenState extends State<ViewRankPanelScreen> {
  List panel = [];
  final yearController = TextEditingController(text: "2026");
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadPanel();
  }

  // ✅ LOAD DATA
  void loadPanel() async {
    setState(() => isLoading = true);
    try {
      final data =
          await RankPanelService.fetchRankPanel(int.parse(yearController.text));
      // Sort: Highest level (SUO) at the top
      data.sort((a, b) => (b['level'] ?? 0).compareTo(a['level'] ?? 0));
      setState(() => panel = data);
    } catch (e) {
      _showSnackBar("Error loading panel", Colors.redAccent);
    } finally {
      setState(() => isLoading = false);
    }
  }

  // 🔥 RESET LOGIC
  void _handleReset() async {
    final year = int.parse(yearController.text);

    // 1. Show Confirmation Dialog
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Reset Rank Panel?",
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(
            "This will permanently delete all assignments for $year. This action cannot be undone.",
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("CANCEL")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("DELETE ALL",
                  style: TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.bold))),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => isLoading = true);
      try {
        // Ensure you have this method in your RankPanelService
        bool success = await RankPanelService.resetPanel(year);
        if (success) {
          setState(() => panel = []);
          _showSnackBar(
              "Rank Panel for $year has been cleared.", Colors.cyanAccent);
        }
      } catch (e) {
        _showSnackBar("Failed to reset database", Colors.redAccent);
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0F172A);
    const cardColor = Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text("CHAIN OF COMMAND",
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: Colors.white)),
        centerTitle: true,
        actions: [
          // 🔥 RESET BUTTON
          if (panel.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded,
                  color: Colors.redAccent),
              onPressed: _handleReset,
              tooltip: "Reset Panel",
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildTopSearchArea(cardColor),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.cyanAccent))
                : panel.isEmpty
                    ? _buildEmptyState()
                    : _buildRankTree(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSearchArea(Color cardColor) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: yearController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.shield_outlined,
                    color: Colors.cyanAccent, size: 20),
                filled: true,
                fillColor: Colors.black26,
                hintText: "Enter Year",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filled(
            style: IconButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black),
            onPressed: loadPanel,
            icon: const Icon(Icons.refresh_rounded),
          )
        ],
      ),
    );
  }

  Widget _buildRankTree() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      itemCount: panel.length,
      itemBuilder: (context, index) {
        final item = panel[index];
        bool isLast = index == panel.length - 1;

        return IntrinsicHeight(
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.cyanAccent.withOpacity(0.3),
                            blurRadius: 8)
                      ],
                    ),
                  ),
                  if (!isLast)
                    Expanded(child: Container(width: 2, color: Colors.white10)),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item["rank_name"].toString().toUpperCase(),
                          style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1)),
                      const SizedBox(height: 5),
                      Text(item["cadet_name"],
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_tree_outlined,
              size: 50, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 10),
          const Text("No Chain of Command found",
              style: TextStyle(color: Colors.white38, fontSize: 13)),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, Color col) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg,
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: col,
        behavior: SnackBarBehavior.floating));
  }
}

