import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/study_material.dart';

class MaterialListView extends StatelessWidget {
  final List<StudyMaterial> materials;
  final VoidCallback onRefresh;

  const MaterialListView({
    super.key,
    required this.materials,
    required this.onRefresh,
  });

  /// Function to handle opening the PDF
  Future<void> _openPdf(BuildContext context, String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File link is missing.")),
      );
      return;
    }

    // Fix for Android Emulator to communicate with local Django server
    final String formattedUrl = url.replaceAll(
        "https://nirmalancc-backend.onrender.com",
        "https://nirmalancc-backend.onrender.com");
    final Uri uri = Uri.parse(formattedUrl);

    try {
      // Check if the device has an app (browser/viewer) that can open the link
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode
              .externalApplication, // Opens in default PDF viewer or Browser
        );
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Could not find an app to open this PDF."),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: const Color(0xFF38BDF8),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: materials.length,
        itemBuilder: (context, index) {
          final item = materials[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF0F172A),
                child: Icon(
                  Icons.picture_as_pdf,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
              title: Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                item.category,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.download_for_offline,
                  color: Color(0xFF38BDF8),
                ),
                // We pass the context from the builder here
                onPressed: () => _openPdf(context, item.fileUrl),
              ),
            ),
          );
        },
      ),
    );
  }
}
