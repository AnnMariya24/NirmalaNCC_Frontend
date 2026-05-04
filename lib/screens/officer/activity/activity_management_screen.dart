import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../services/activity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityManagementScreen extends StatefulWidget {
  const ActivityManagementScreen({super.key});

  @override
  State<ActivityManagementScreen> createState() =>
      _ActivityManagementScreenState();
}

class _ActivityManagementScreenState extends State<ActivityManagementScreen> {
  List activities = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadActivities();
  }

  Future<void> loadActivities() async {
    setState(() => loading = true);
    try {
      final data = await ActivityService.fetchActivities();
      if (!mounted) return;
      setState(() => activities = data);
    } catch (e) {
      _showSnackBar("Failed to load activities", Colors.red);
    }
    setState(() => loading = false);
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating),
    );
  }
////////////////////////////////////////////////////////////
// DELETE ACTIVITY
////////////////////////////////////////////////////////////

  Future<void> deleteActivity(int id) async {
    try {
      await ActivityService.deleteActivity(id);

      loadActivities();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Activity deleted")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Delete failed")),
      );
    }
  }

////////////////////////////////////////////////////////////
// UI
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 2, 9, 30),
      // Custom Gradient AppBar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Activities",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: loadActivities,
                        icon: const Icon(Icons.refresh, color: Colors.white),
                      )
                    ],
                  ),
                  const Text("Manage parade and event sessions",
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: showCreateActivityDialog,
        backgroundColor: const Color(0xFF1E3C72),
        icon: const Icon(Icons.add, color: Colors.white),
        label:
            const Text("New Activity", style: TextStyle(color: Colors.white)),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadActivities,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 20, bottom: 100),
                itemCount: activities.length,
                itemBuilder: (context, index) =>
                    _buildActivityCard(activities[index]),
              ),
            ),
    );
  }

  Widget _buildActivityCard(Map activity) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color.fromARGB(158, 59, 91, 168),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: const Color.fromARGB(255, 102, 85, 85).withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(255, 241, 244, 244).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.event_available,
                    color: Color.fromARGB(255, 1, 8, 21)),
              ),
              title: Text(activity["title"],
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        activity["location"] ?? "No Location",
                        style: const TextStyle(color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(activity["date"],
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Container(
              color: Colors.grey.withOpacity(0.02),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton.icon(
                    onPressed: () => _showQRModal(activity),
                    icon: const Icon(Icons.qr_code,
                        size: 20, color: Colors.green),
                    label: const Text("START QR",
                        style: TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    onPressed: () => showEditActivityDialog(activity),
                    icon: const Icon(Icons.edit_outlined,
                        size: 20, color: Colors.blue),
                    label: const Text("EDIT",
                        style: TextStyle(color: Colors.blue)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () => _confirmDelete(activity["id"]),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

////////////////////////////////////////////////////////////
// INTEGRATED QR MODAL
////////////////////////////////////////////////////////////

  void _showQRModal(Map activity) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => _QRGeneratorModal(activity: activity),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Activity?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              deleteActivity(id);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

////////////////////////////////////////////////////////////
// CREATE ACTIVITY DIALOG
////////////////////////////////////////////////////////////

  void showCreateActivityDialog() {
    final titleController = TextEditingController();
    final locationController = TextEditingController();

    String type = "OFFICIAL_PARADE";
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Create Activity"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: "Location"),
              ),
              DropdownButtonFormField(
                initialValue: type,
                items: const [
                  DropdownMenuItem(
                      value: "OFFICIAL_PARADE", child: Text("Official Parade")),
                  DropdownMenuItem(
                      value: "UNOFFICIAL_PARADE",
                      child: Text("Unofficial Parade")),
                  DropdownMenuItem(value: "CAMP", child: Text("Camp")),
                  DropdownMenuItem(value: "EVENT", child: Text("Event")),
                ],
                onChanged: (value) {
                  type = value!;
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                child: const Text("Select Date"),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate:
                        DateTime.now().subtract(const Duration(days: 14)),
                    lastDate: DateTime.now(),
                  );

                  if (picked != null) {
                    selectedDate = picked;
                  }
                },
              )
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Create"),
              onPressed: () async {
                try {
                  await ActivityService.createActivity(
                    title: titleController.text,
                    type: type,
                    date: selectedDate,
                    location: locationController.text,
                  );

                  if (!mounted) return;

                  Navigator.pop(context);

                  loadActivities();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Activity creation failed")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

////////////////////////////////////////////////////////////
// EDIT ACTIVITY
////////////////////////////////////////////////////////////

  void showEditActivityDialog(Map activity) {
    final titleController = TextEditingController(text: activity["title"]);

    final locationController =
        TextEditingController(text: activity["location"]);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Activity"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: "Location"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              child: const Text("Update"),
              onPressed: () async {
                await ActivityService.updateActivity(
                  id: activity["id"],
                  title: titleController.text,
                  location: locationController.text,
                );

                if (!mounted) return;

                Navigator.pop(context);

                loadActivities();
              },
            ),
          ],
        );
      },
    );
  }
}



class _QRGeneratorModal extends StatefulWidget {
  final Map activity;
  const _QRGeneratorModal({required this.activity});

  @override
  State<_QRGeneratorModal> createState() => _QRGeneratorModalState();
}

class _QRGeneratorModalState extends State<_QRGeneratorModal> {
  String? qrCode;
  bool loading = false;

  Future<void> generateQR() async {
  setState(() => loading = true);
  
  try {
    // 2. Retrieve the token
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('access_token'); // Make sure this key matches your login save key

    final response = await http.post(
      Uri.parse('https://nirmalancc-backend.onrender.com/api/officer/qr/generate/'),
      headers: {
        "Content-Type": "application/json",
        // 3. Add the Bearer Token here
        "Authorization": "Bearer $token", 
      },
      body: jsonEncode({
        "activity": widget.activity['id'],
        "valid_until": DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      setState(() => qrCode = data['qr_code']);
    } else {
      print("Auth Error: ${response.statusCode} - ${response.body}");
    }
  } catch (e) {
    print("Network Error: $e");
  } finally {
    setState(() => loading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 20),
          Text(widget.activity["title"],
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text("Cadet Attendance Check-in",
              style: TextStyle(color: Colors.grey)),
          const Spacer(),
          if (loading)
            const CircularProgressIndicator()
          else if (qrCode != null)
            Column(
              children: [
                QrImageView(
                    data: qrCode!,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: Colors.white),
                const SizedBox(height: 20),
                const Text("Scan to mark Present",
                    style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text("Valid for 30 minutes",
                    style: TextStyle(color: Colors.grey[600])),
              ],
            )
          else
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3C72),
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: generateQR,
              icon: const Icon(Icons.play_circle_fill),
              label: const Text("GENERATE SESSION QR"),
            ),
          const Spacer(),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close")),
        ],
      ),
    );
  }
}
