import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Add this to pubspec.yaml
import '../../../services/report_service.dart';

class OfficerReportListScreen extends StatefulWidget {
  const OfficerReportListScreen({super.key});

  @override
  State<OfficerReportListScreen> createState() =>
      _OfficerReportListScreenState();
}

class _OfficerReportListScreenState extends State<OfficerReportListScreen> {
  final Color _accentColor = const Color(0xFF38BDF8);
  final Color _bg = const Color(0xFF0F172A);
  final Color _card = const Color(0xFF1E293B);

  // Method to refresh the list after an action
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _card,
          elevation: 0,
          title: const Text("NCC Report Management",
              style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: TabBar(
            indicatorColor: _accentColor,
            labelColor: _accentColor,
            unselectedLabelColor: Colors.white38,
            tabs: const [
              Tab(text: "PENDING", icon: Icon(Icons.pending_actions)),
              Tab(text: "HISTORY", icon: Icon(Icons.history_edu)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildReportList(statusFilter: 'PENDING'),
            _buildReportList(statusFilter: 'APPROVED'),
          ],
        ),
      ),
    );
  }

  Widget _buildReportList({required String statusFilter}) {
    return FutureBuilder<List<dynamic>>(
      future: ReportService.getOfficerReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final reports =
            snapshot.data?.where((r) => r['status'] == statusFilter).toList() ??
                [];

        if (reports.isEmpty) {
          return Center(
              child: Text("No $statusFilter reports found",
                  style: const TextStyle(color: Colors.white38)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reports.length,
          itemBuilder: (context, index) {
            final report = reports[index];
            return Card(
              color: _card,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(report['title'],
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text("Cadet: ${report['generated_by_name']}",
                        style: TextStyle(color: _accentColor, fontSize: 13)),
                    Text(
                        "Type: ${report['report_type']} • Date: ${report['event_date']}",
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios,
                    color: Colors.white24, size: 16),
                onTap: () => _showReviewDialog(report),
              ),
            );
          },
        );
      },
    );
  }

  void _showReviewDialog(dynamic report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _ReportReviewSheet(
        report: report,
        onActionComplete: _refresh, // Refresh UI after approval/rejection
      ),
    );
  }
}

class _ReportReviewSheet extends StatefulWidget {
  final dynamic report;
  final VoidCallback onActionComplete;
  const _ReportReviewSheet(
      {required this.report, required this.onActionComplete});

  @override
  State<_ReportReviewSheet> createState() => _ReportReviewSheetState();
}

class _ReportReviewSheetState extends State<_ReportReviewSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open the file")),
        );
      }
    }
  }

  Future<void> _updateStatus(String status) async {
    setState(() => _isLoading = true);
    bool success = await ReportService.updateReportStatus(
      reportId: widget.report['id'],
      status: status,
      remarks: _remarksController.text,
    );
    setState(() => _isLoading = false);

    if (success && mounted) {
      widget.onActionComplete();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.report['title'],
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _infoRow(
              Icons.location_on, widget.report['location'] ?? "No location"),
          _infoRow(Icons.person,
              "Submitted by: ${widget.report['generated_by_name']}"),
          const Divider(color: Colors.white10, height: 30),
          ElevatedButton.icon(
            onPressed: () => _launchURL(widget.report['file']),
            icon: const Icon(Icons.file_open),
            label: const Text("VIEW ATTACHED DOCUMENT"),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF38BDF8).withOpacity(0.1),
                foregroundColor: const Color(0xFF38BDF8),
                minimumSize: const Size(double.infinity, 50)),
          ),
          const SizedBox(height: 20),
          const Text("Officer Remarks",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          TextField(
            controller: _remarksController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF0F172A),
                hintText: "Enter feedback for cadet...",
                hintStyle: const TextStyle(color: Colors.white24),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none)),
          ),
          const SizedBox(height: 20),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _updateStatus('REJECTED'),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red)),
                    child: const Text("REJECT",
                        style: TextStyle(color: Colors.red)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus('APPROVED'),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("APPROVE"),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white38),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
