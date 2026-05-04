import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/notice_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List notifications = [];
  bool isLoading = true;
  String userRole = "CADET"; // Default role

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      // 1. Fetch data from service
      final List<dynamic> data = await NoticeService.fetchNotifications();

      // 2. Get User Role safely
      // Note: Ensure AuthService has a static getRole() method that returns Future<String?>
      final String? storedRole = await AuthService.getRole();

      // 3. Logic: Filter out notifications older than 30 days
      final now = DateTime.now();

      // Explicitly cast 'n' as Map to avoid "type 'dynamic' has no instance getter '[]'"
      final filteredData = data.where((n) {
        final Map<String, dynamic> item = n as Map<String, dynamic>;

        if (item["created_at"] == null) return true;

        try {
          final createdAt = DateTime.parse(item["created_at"]);
          return now.difference(createdAt).inDays <= 30;
        } catch (e) {
          return true; // If date parsing fails, show it anyway
        }
      }).toList();

      if (mounted) {
        setState(() {
          // USE filteredData HERE, not data
          notifications = filteredData;
          userRole = storedRole ?? "CADET";
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      print("Notification Screen Error: $e");
    }
  }

  // --- ACTIONS: EDIT & DELETE ---

  Future<void> _handleDelete(String? groupId) async {
    if (groupId == null) return;

    final bool confirm = await _showConfirmDialog("RETRACT NOTICE",
        "This alert will be permanently removed for ALL cadets. Proceed?");

    if (confirm) {
      try {
        await NoticeService.deleteNotificationGroup(groupId);
        _showSnackBar("Notice Retracted", Colors.green);
        loadNotifications(); // Refresh list
      } catch (e) {
        _showSnackBar("Error deleting notice", Colors.redAccent);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A120E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: const Color(0xFF0A120E).withOpacity(0.7)),
          ),
        ),
        title: const Text(
          "TACTICAL ALERTS",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : RefreshIndicator(
              onRefresh: loadNotifications,
              color: const Color(0xFFD4AF37),
              child: notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 110, 16, 20),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) =>
                          _buildNotificationCard(notifications[index]),
                    ),
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> n) {
    final bool isRead = n["is_read"] ?? false;
    final String? groupId = n["group_id"]; // Ensure backend provides this
    final bool isOfficer = userRole == "OFFICER";

    final String timeStr = n["created_at"] != null
        ? DateFormat('MMM dd • HH:mm').format(DateTime.parse(n["created_at"]))
        : "Just now";

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GestureDetector(
        onTap: () async {
          if (!isRead) {
            await NoticeService.markNotificationRead(n["id"]);
            loadNotifications();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: isRead
                ? const Color(0xFF1B2A24).withOpacity(0.3)
                : const Color(0xFF1B2A24).withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFFD4AF37).withOpacity(0.3),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                if (!isRead)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 4, color: const Color(0xFFD4AF37)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusIcon(isRead),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(timeStr.toUpperCase(),
                                    style: TextStyle(
                                      color: isRead
                                          ? Colors.white30
                                          : const Color(0xFFD4AF37),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    )),
                                // SETTINGS SYMBOL: Only visible to Officers
                                if (isOfficer) _buildOfficerMenu(n, groupId),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n["title"] ?? "Alert",
                                style: TextStyle(
                                  color: isRead ? Colors.white60 : Colors.white,
                                  fontSize: 15,
                                  fontWeight: isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                )),
                            const SizedBox(height: 4),
                            Text(n["message"] ?? "",
                                style: TextStyle(
                                  color:
                                      isRead ? Colors.white24 : Colors.white70,
                                  fontSize: 13,
                                  height: 1.4,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isRead) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color:
            isRead ? Colors.white10 : const Color(0xFFD4AF37).withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isRead
            ? Icons.notifications_none_rounded
            : Icons.notifications_active_rounded,
        color: isRead ? Colors.white38 : const Color(0xFFD4AF37),
        size: 20,
      ),
    );
  }

  Widget _buildOfficerMenu(Map<String, dynamic> n, String? groupId) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.settings, color: Colors.white38, size: 18),
      color: const Color(0xFF1B2A24),
      onSelected: (value) {
        if (value == 'delete') _handleDelete(groupId);
        if (value == 'edit') {
          // Logic for Edit Modal goes here
          _showSnackBar("Edit mode initiated", Colors.blue);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Text("Edit Alert",
              style: TextStyle(color: Colors.white, fontSize: 13)),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Text("Delete Alert",
              style: TextStyle(color: Colors.redAccent, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_rounded,
              color: Colors.white.withOpacity(0.1), size: 80),
          const SizedBox(height: 16),
          const Text("Clear Skies. No Recent Alerts.",
              style: TextStyle(color: Colors.white38, fontSize: 14)),
        ],
      ),
    );
  }

  // --- HELPERS ---

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating),
    );
  }

  Future<bool> _showConfirmDialog(String title, String content) async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1B2A24),
            title: Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            content: Text(content,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("CANCEL",
                      style: TextStyle(color: Colors.white38))),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("DELETE ALL",
                      style: TextStyle(color: Colors.redAccent))),
            ],
          ),
        ) ??
        false;
  }
}
