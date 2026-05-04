import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/material_service.dart'; // Ensure this points to your service file
import '../../../models/study_material.dart'; // Ensure this points to your model file

class CadetMaterialScreen extends StatefulWidget {
  const CadetMaterialScreen({super.key});

  @override
  State<CadetMaterialScreen> createState() => _CadetMaterialScreenState();
}

class _CadetMaterialScreenState extends State<CadetMaterialScreen> {
  late Future<List<StudyMaterial>> _materialsFuture;

  @override
  void initState() {
    super.initState();
    _materialsFuture = MaterialService.getMaterials();
  }

  // Function to refresh the list
  Future<void> _refreshMaterials() async {
    setState(() {
      _materialsFuture = MaterialService.getMaterials();
    });
  }

  // Function to open the PDF in the browser/viewer
  Future<void> _downloadOrView(String? url) async {
    if (url == null || url.isEmpty) {
      _showSnackBar("Invalid file link. Contact your Officer.");
      return;
    }

    final Uri uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        _showSnackBar("Could not open the PDF viewer.");
      }
    } catch (e) {
      _showSnackBar("Error opening file: $e");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF1E293B)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0F172A);
    const cardColor = Color(0xFF1E293B);
    const accentColor = Color(0xFF38BDF8);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "UNIT LIBRARY",
          style: GoogleFonts.orbitron(
              fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: true,
        backgroundColor: cardColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refreshMaterials,
            icon: const Icon(Icons.refresh, color: Colors.white70),
          )
        ],
      ),
      body: FutureBuilder<List<StudyMaterial>>(
        future: _materialsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: accentColor));
          } else if (snapshot.hasError) {
            return _buildErrorState();
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final materials = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refreshMaterials,
            color: accentColor,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: materials.length,
              itemBuilder: (context, index) {
                return _buildMaterialCard(
                    materials[index], cardColor, accentColor);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildMaterialCard(
      StudyMaterial item, Color cardColor, Color accentColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.picture_as_pdf,
              color: Colors.redAccent, size: 28),
        ),
        title: Text(
          item.title,
          style: GoogleFonts.inter(
              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              item.category.toUpperCase(),
              style: TextStyle(
                  color: accentColor.withOpacity(0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              "Shared: ${DateFormat('dd MMM yyyy').format(item.uploadedAt)}",
              style: const TextStyle(color: Colors.white24, fontSize: 10),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.download_for_offline,
              color: Color(0xFF38BDF8), size: 30),
          onPressed: () => _downloadOrView(item.fileUrl),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_outlined,
              size: 60, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text("No materials shared by HQ yet.",
              style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 50, color: Colors.redAccent),
          const SizedBox(height: 16),
          const Text("Connection failed. Check your network.",
              style: TextStyle(color: Colors.white70)),
          TextButton(
              onPressed: _refreshMaterials,
              child: const Text("TRY AGAIN",
                  style: TextStyle(color: Color(0xFF38BDF8)))),
        ],
      ),
    );
  }
}
