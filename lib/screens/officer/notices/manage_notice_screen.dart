import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../services/notice_service.dart';
import 'edit_notice_screen.dart';

class ManageNoticeScreen extends StatefulWidget {
  const ManageNoticeScreen({super.key});

  @override
  State<ManageNoticeScreen> createState() => _ManageNoticeScreenState();
}

class _ManageNoticeScreenState extends State<ManageNoticeScreen> {
  List notices = [];
  bool loading = true;

  // --- Tactical Theme Colors ---
  static const kMilBackground = Color(0xFF1B1E1A);
  static const kMilGlass = Color(0xFF252A22);
  static const kMilAccent = Color(0xFF78866B);
  static const kMilWarning = Color(0xFFBF652F);
  static const kMilCritical = Color(0xFFAC5D5D);

  @override
  void initState() {
    super.initState();
    loadNotices();
  }

  Future<void> loadNotices() async {
    setState(() => loading = true);
    try {
      final data = await NoticeService.fetchOfficerNotices();
      if (!mounted) return;
      setState(() {
        notices = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("COMMUNICATION ERROR: DATA LINK FAILED")));
    }
  }

  Future<void> deleteNotice(int id) async {
    // Rigid, Tactical Dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kMilBackground,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text("TERMINATE NOTICE?",
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1)),
        content: const Text("DELETING THIS INTEL CANNOT BE REVERSED.",
            style: TextStyle(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("ABORT", style: TextStyle(color: kMilAccent))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: kMilCritical,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("CONFIRM TERMINATION"),
          )
        ],
      ),
    );

    if (confirm != true) return;
    try {
      await NoticeService.deleteNotice(id);
      await loadNotices();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("OPERATION FAILED")));
    }
  }

  Color priorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case "HIGH":
        return kMilCritical;
      case "MEDIUM":
        return kMilWarning;
      default:
        return kMilAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kMilBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("COMMS LOG / NOTICES",
            style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Tactical Texture
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: Image.network(
                "https://www.transparenttextures.com/patterns/dust.png",
                repeat: ImageRepeat.repeat,
                color: kMilAccent,
              ),
            ),
          ),

          loading
              ? const Center(
                  child: CircularProgressIndicator(color: kMilAccent))
              : notices.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      color: kMilAccent,
                      backgroundColor: kMilGlass,
                      onRefresh: loadNotices,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 120, 16, 20),
                        itemCount: notices.length,
                        itemBuilder: (context, index) {
                          return _buildTacticalNoticeCard(notices[index]);
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 80, color: kMilAccent.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text("NO ACTIVE INTELLIGENCE",
              style: TextStyle(
                  color: kMilAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildTacticalNoticeCard(Map<String, dynamic> notice) {
    Color pColor = priorityColor(notice["priority"] ?? "LOW");

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4), // Rigid
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kMilGlass.withOpacity(0.4),
              border: Border(
                  left: BorderSide(color: pColor, width: 4),
                  right:
                      BorderSide(color: kMilAccent.withOpacity(0.1), width: 1),
                  top: BorderSide(color: kMilAccent.withOpacity(0.1), width: 1),
                  bottom:
                      BorderSide(color: kMilAccent.withOpacity(0.1), width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notice["title"].toString().toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: pColor.withOpacity(0.2),
                          border: Border.all(color: pColor)),
                      child: Text(
                        notice["priority"].toString().toUpperCase(),
                        style: TextStyle(
                            color: pColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  notice["message"],
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                      height: 1.5),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text("REF_ID: #${notice["id"]}",
                        style: TextStyle(
                            color: kMilAccent.withOpacity(0.5),
                            fontSize: 10,
                            fontFamily: 'monospace')),
                    const Spacer(),
                    _actionBtn(
                      icon: Icons.edit_square,
                      color: kMilAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EditNoticeScreen(notice: notice)),
                      ).then((_) => loadNotices()),
                    ),
                    const SizedBox(width: 12),
                    _actionBtn(
                      icon: Icons.delete_forever,
                      color: kMilCritical.withOpacity(0.7),
                      onTap: () => deleteNotice(notice["id"]),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(
      {required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          color: color.withOpacity(0.05),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
