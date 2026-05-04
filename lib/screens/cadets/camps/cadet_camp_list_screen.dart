import 'package:flutter/material.dart';
import '../../../services/camp_service.dart';

class CadetCampListScreen extends StatefulWidget {
  const CadetCampListScreen({super.key});

  @override
  State<CadetCampListScreen> createState() => _CadetCampListScreenState();
}

class _CadetCampListScreenState extends State<CadetCampListScreen> {
  List<dynamic> camps = []; // Specified type for better clarity
  bool loading = true;
  Set<int> processingIds = {};

  // Color Palette
  static const Color darkBg = Color(0xFF0F1113);
  static const Color cardBg = Color(0xFF1C1F26);
  static const Color accentBlue = Color(0xFF00D1FF);
  static const Color accentGreen = Color(0xFF00E676);

  @override
  void initState() {
    super.initState();
    loadCamps();
  }

  Future<void> loadCamps() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final data = await CampService.fetchCadetCamps();
      if (!mounted) return;
      setState(() {
        camps = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  Future<void> expressInterest(int campId) async {
    setState(() => processingIds.add(campId));
    try {
      // Assuming your service returns a successful response
      await CampService.showInterest(campId);

      if (!mounted) return;

      // UPDATE LOCAL STATE IMMEDIATELY
      setState(() {
        final index = camps.indexWhere((c) => c['id'] == campId);
        if (index != -1) {
          // We update the map directly
          camps[index]['is_applied'] = true;
          // If your backend changes seats on the fly, you'd decrement here too
          if (camps[index]['seats_left'] != null &&
              camps[index]['seats_left'] > 0) {
            camps[index]['seats_left'] -= 1;
          }
        }
      });

      _showSuccessSnackBar("Application Successful!");

      // Refresh from server to ensure data integrity
      loadCamps();
    } catch (e) {
      _showSuccessSnackBar("You have already applied or an error occurred.");
    } finally {
      if (mounted) {
        setState(() => processingIds.remove(campId));
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: accentGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This list will automatically update whenever setState is called
    final List<dynamic> interestedCamps =
        camps.where((c) => c['is_applied'] == true).toList();

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text("Available Camps",
            style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
              onPressed: loadCamps,
              icon: const Icon(Icons.refresh_rounded, color: accentBlue))
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: accentBlue))
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    color: accentBlue,
                    onRefresh: loadCamps,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      itemCount: camps.length,
                      itemBuilder: (context, index) =>
                          _buildDarkCampCard(camps[index]),
                    ),
                  ),
                ),
                // Only show if there are interested camps
                if (interestedCamps.isNotEmpty)
                  _buildInterestedSection(interestedCamps),
              ],
            ),
    );
  }

  Widget _buildDarkCampCard(dynamic camp) {
    final bool isApplied = camp['is_applied'] ?? false;
    final int seats = camp['seats_left'] ?? 0;
    final bool isProcessing = processingIds.contains(camp['id']);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isApplied
                  ? accentBlue.withOpacity(0.2)
                  : Colors.white.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20)),
            ),
            child: Text(
              camp['camp_type'] ?? "CAMP",
              style: TextStyle(
                  color: isApplied ? accentBlue : Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(camp['title'] ?? 'Title',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_pin, color: accentBlue, size: 16),
                    const SizedBox(width: 5),
                    Text(camp['location'] ?? 'Location',
                        style: const TextStyle(color: Colors.white60)),
                    const Spacer(),
                    Text("$seats Seats Left",
                        style: TextStyle(
                            color:
                                seats < 5 ? Colors.orangeAccent : accentGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (isApplied || seats <= 0 || isProcessing)
                        ? null
                        : () => expressInterest(camp['id']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGreen,
                      disabledBackgroundColor: isApplied
                          ? accentBlue.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(isApplied ? "INTEREST MARKED" : "SHOW INTEREST",
                            style: TextStyle(
                                color: isApplied ? accentBlue : Colors.black,
                                fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestedSection(List<dynamic> interestedCamps) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 20, bottom: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25),
            child: Text("MY INTERESTS",
                style: TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontSize: 12)),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: interestedCamps.length,
              itemBuilder: (context, index) =>
                  _buildInterestedTile(interestedCamps[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestedTile(dynamic camp) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accentBlue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(camp['title'] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: accentBlue, size: 14),
              SizedBox(width: 5),
              Text("Interested",
                  style: TextStyle(
                      color: accentBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
