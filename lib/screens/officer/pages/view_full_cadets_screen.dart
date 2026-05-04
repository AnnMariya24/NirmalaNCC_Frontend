import 'package:flutter/material.dart';
import '../../../services/officer_service.dart';
import '../officer_cadet_profile_screen.dart';

class ViewFullCadetsScreen extends StatefulWidget {
  const ViewFullCadetsScreen({super.key});

  @override
  State<ViewFullCadetsScreen> createState() => _ViewFullCadetsScreenState();
}

class _ViewFullCadetsScreenState extends State<ViewFullCadetsScreen> {
  List<dynamic> cadets = [];

  String trainingYear = "2025";
  String division = "";
  String search = "";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCadets();
  }

  ////////////////////////////////////////////////////////////
  // LOAD CADETS
  ////////////////////////////////////////////////////////////

  Future<void> loadCadets() async {
    setState(() => loading = true);

    final data = await OfficerService.fetchCadets(
      trainingYear: trainingYear,
      division: division,
      search: search,
    );

    if (!mounted) return;

    setState(() {
      cadets = data;
      loading = false;
    });
  }

  ////////////////////////////////////////////////////////////
  // BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Cadets"),
      ),
      body: Column(
        children: [
          //////////////////////////////////////////////////
          // FILTER SECTION
          //////////////////////////////////////////////////

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: trainingYear,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: "2025",
                            child: Text("2025 - 2028"),
                          ),
                          DropdownMenuItem(
                            value: "2024",
                            child: Text("2024 - 2027"),
                          ),
                          DropdownMenuItem(
                            value: "2023",
                            child: Text("2023 - 2026"),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;

                          setState(() {
                            trainingYear = value;
                          });

                          loadCadets();
                        },
                        decoration: const InputDecoration(
                          labelText: "Training Year",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: division.isEmpty ? null : division,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: "SD",
                            child: Text("Senior Division"),
                          ),
                          DropdownMenuItem(
                            value: "SW",
                            child: Text("Senior Wing"),
                          ),
                          DropdownMenuItem(
                            value: "JD",
                            child: Text("Junior Division"),
                          ),
                          DropdownMenuItem(
                            value: "JW",
                            child: Text("Junior Wing"),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            division = value ?? "";
                          });

                          loadCadets();
                        },
                        decoration: const InputDecoration(
                          labelText: "Division",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                //////////////////////////////////////////////////
                // SEARCH
                //////////////////////////////////////////////////

                TextField(
                  decoration: const InputDecoration(
                    hintText:
                        "Search by Name, Cadet Number, Blood Group or Department",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      search = value;
                    });

                    loadCadets();
                  },
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////
          // CADET LIST
          //////////////////////////////////////////////////

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : cadets.isEmpty
                    ? const Center(child: Text("No cadets found"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: cadets.length,
                        itemBuilder: (context, index) {
                          final cadet = cadets[index];

                          return _cadetCard(cadet);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  // CADET CARD
  ////////////////////////////////////////////////////////////

  Widget _cadetCard(dynamic cadet) {
    String? photo = cadet["profile_photo"];

    const baseUrl = "https://nirmalancc-backend.onrender.com";

    String? imageUrl;

    if (photo != null && photo.isNotEmpty) {
      imageUrl = photo.startsWith("http") ? photo : "$baseUrl$photo";
    }

    bool isActive = cadet["is_approved"] ?? false;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            //////////////////////////////////////////////////////
            // PROFILE IMAGE
            //////////////////////////////////////////////////////

            CircleAvatar(
              radius: 32,
              backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
              child: imageUrl == null ? const Icon(Icons.person) : null,
            ),

            const SizedBox(width: 16),

            //////////////////////////////////////////////////////
            // CADET DETAILS
            //////////////////////////////////////////////////////

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cadet["name"] ?? "Unknown",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Cadet No: ${cadet["cadet_number"] ?? ""}",
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cadet["division"] ?? "",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            //////////////////////////////////////////////////////
            // STATUS + BUTTON
            //////////////////////////////////////////////////////

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.withOpacity(0.15)
                        : Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isActive ? "Approved" : "Pending",
                    style: TextStyle(
                      color: isActive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OfficerCadetProfileScreen(
                          cadetId: cadet["id"],
                        ),
                      ),
                    );
                  },
                  child: const Text("View More"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
