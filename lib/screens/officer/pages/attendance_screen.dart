import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../services/activity_service.dart';
import '../../../services/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // State Variables
  List<dynamic> cadets = [];
  List<dynamic> attendanceSummary = [];
  Map<int, bool> attendanceMapping = {};

  bool loading = false;
  String selectedBatch = "2023"; // Default Batch
  String division = "SW";
  DateTime selectedDate = DateTime.now();
  int activityId = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInitialData();
  }

  void _loadInitialData() {
    loadCadetList();
    loadStats();
    loadActivities(); // Load activities for the dropdown
  }

  List<dynamic> activities = [];
  dynamic selectedActivity; // This will hold the full Activity object

// 2. Fetch activities in initState
  Future<void> loadActivities() async {
    try {
      // You'll need to create this endpoint in Django
      final data = await ActivityService.fetchActivities();
      setState(() {
        activities = data;
        print("Activities found: ${activities.length}");
        if (activities.isNotEmpty) selectedActivity = activities[0];
      });
    } catch (e) {
      print("Error loading activities: $e");
    }
  }
  // --- DATABASE LOGIC ---

  Future<void> loadCadetList() async {
    setState(() => loading = true);
    try {
      final data = await AttendanceService.fetchCadets(
        division: division,
        trainingYear: selectedBatch,
      );
      setState(() {
        cadets = data;
        attendanceMapping.clear();
        for (var cadet in cadets) {
          attendanceMapping[cadet["id"]] = true; // Default to present
        }
      });
    } catch (e) {
      _showSnackBar("Failed to load batch data");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> loadStats() async {
    // Use the selectedBatch from your dropdown
    String batchToFetch = selectedBatch;

    try {
      // Pass the batch to the service
      final data = await AttendanceService.fetchAttendanceSummary(
          trainingYear: batchToFetch);
      setState(() {
        attendanceSummary = data;
      });
    } catch (e) {
      print("Stat Load Error: $e");
    }
  }

  setBulkStatus(bool status) {
    setState(() {
      for (var cadet in cadets) {
        attendanceMapping[cadet["id"]] = status;
      }
    });
  }

  // --- ADD THIS INSIDE _AttendanceScreenState ---
  Future<void> saveAttendance() async {
    if (selectedActivity == null) {
      _showSnackBar("Please select an activity first");
      return;
    }

    setState(() => loading = true);
    try {
      final records = cadets.map((cadet) {
        return {
          "cadet_id": cadet["id"],
          "status":
              attendanceMapping[cadet["id"]] == true ? "PRESENT" : "ABSENT"
        };
      }).toList();

      final success = await AttendanceService.submitAttendance(
        activityId: selectedActivity['id'],
        date: selectedDate,
        records: records,
      );

      if (!mounted) return;

      if (success) {
        _showSnackBar("Attendance marked and locked successfully!");

        setState(() {
          // --- THE FIX: UPDATE THE LOCAL LIST TO LOCK THE SWITCHES ---
          for (var cadet in cadets) {
            cadet["is_marked"] = true;
          }
        });

        loadStats(); // Refresh the insights bars
      } else {
        _showSnackBar("Failed to save attendance.");
      }
    } catch (e) {
      _showSnackBar("An error occurred: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // --- UI BUILDER ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dark Glassmorphism Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F2027),
                  Color(0xFF203A43),
                  Color(0xFF2C5364)
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                _buildTabNavigation(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMarkingPanel(),
                      _buildAnalyticsPanel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("NCC OFFICER PORTAL",
                  style: TextStyle(
                      color: Colors.cyanAccent,
                      letterSpacing: 1.2,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              Text("Attendance Management",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          _glassContainer(
            padding: const EdgeInsets.all(8),
            child: const Icon(Icons.shield_outlined,
                color: Colors.white, size: 20),
          )
        ],
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: _glassContainer(
        padding: const EdgeInsets.all(4),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(10), color: Colors.white10),
          labelColor: Colors.cyanAccent,
          unselectedLabelColor: Colors.white54,
          tabs: const [Tab(text: "Marking"), Tab(text: "Insights")],
        ),
      ),
    );
  }

  // PANEL 1: MARKING SYSTEM
  Widget _buildMarkingPanel() {
    return Column(
      children: [
        _buildSelectionHeader(),
        _buildBulkActions(),
        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.cyanAccent))
              : _buildCadetGrid(),
        ),
        _buildSubmitButton(),
      ],
    );
  }

  Widget _buildSelectionHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // 1. Date Picker
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: () async {
                final p = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now());
                if (p != null) setState(() => selectedDate = p);
              },
              child: _glassContainer(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: Colors.cyanAccent),
                    const SizedBox(width: 8),
                    Text("${selectedDate.day}/${selectedDate.month}",
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 2. NEW: Activity Dropdown
          Expanded(
            flex: 3,
            child: _glassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<dynamic>(
                  value: selectedActivity,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF1B2D36),
                  hint: const Text("Activity",
                      style: TextStyle(color: Colors.white54, fontSize: 13)),
                  items: activities.map((act) {
                    return DropdownMenuItem(
                      value: act,
                      child: Text(act['title'] ?? "Unknown",
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      selectedActivity = val;
                      // Automatically set the UI date to the activity's date
                      if (val['date'] != null) {
                        selectedDate = DateTime.parse(val['date']);
                      }
                    });
                  },
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 3. Batch Selector
          Expanded(
            flex: 2,
            child: _glassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedBatch,
                  dropdownColor: const Color(0xFF1B2D36),
                  icon:
                      const Icon(Icons.arrow_drop_down, color: Colors.white54),
                  isExpanded: true,
                  items: ["2023", "2024", "2025"].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text("B. $value", // Shortened to fit Row
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => selectedBatch = val!);
                    loadCadetList();
                    loadStats();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        children: [
          _actionChip("Mark All Present", Colors.greenAccent,
              () => setBulkStatus(true)),
          const SizedBox(width: 10),
          _actionChip(
              "Mark All Absent", Colors.redAccent, () => setBulkStatus(false)),
        ],
      ),
    );
  }

  Widget _actionChip(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          // ignore: deprecated_member_use
          border: Border.all(color: color.withOpacity(0.5)),
          color: color.withOpacity(0.05),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCadetGrid() {
    if (cadets.isEmpty) {
      return const Center(
          child: Text("No cadets found for this batch",
              style: TextStyle(color: Colors.white38)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cadets.length,
      itemBuilder: (context, i) {
        final cadet = cadets[i];

        // 1. Check if attendance was already marked in the database
        // This 'is_marked' should come from your API response
        bool alreadySaved = cadet["is_marked"] ?? false;

        bool isPresent = attendanceMapping[cadet["id"]] ?? true;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _glassContainer(
            // 2. Visually dim the card if it's already locked
            child: Opacity(
              opacity: alreadySaved ? 0.6 : 1.0,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isPresent
                      ? Colors.greenAccent.withOpacity(0.1)
                      : Colors.redAccent.withOpacity(0.1),
                  child: Text(cadet["name"][0],
                      style: TextStyle(
                          color: isPresent
                              ? Colors.greenAccent
                              : Colors.redAccent)),
                ),
                title: Row(
                  children: [
                    Text(cadet["name"],
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14)),
                    if (alreadySaved) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.lock, color: Colors.white24, size: 12),
                    ]
                  ],
                ),
                subtitle: Text(cadet["cadet_number"],
                    style:
                        const TextStyle(color: Colors.white30, fontSize: 11)),
                trailing: Switch(
                  value: isPresent,
                  activeThumbColor: Colors.greenAccent,
                  inactiveThumbColor: Colors.redAccent,
                  // 3. IF ALREADY SAVED, DISABLE THE SWITCH (null onChanged)
                  onChanged: alreadySaved
                      ? null
                      : (v) =>
                          setState(() => attendanceMapping[cadet["id"]] = v),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // PANEL 2: INSIGHTS (POSTGRESQL STATS)
  Widget _buildAnalyticsPanel() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text("Batch Performance Summary",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: attendanceSummary.length,
            itemBuilder: (context, i) {
              final item = attendanceSummary[i];
              double perc = (item['percentage'] ?? 0.0).toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _glassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['name'],
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            LinearProgressIndicator(
                              value: perc / 100,
                              backgroundColor: Colors.white10,
                              color: perc > 75
                                  ? Colors.cyanAccent
                                  : Colors.orangeAccent,
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Text("${perc.toInt()}%",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient:
              const LinearGradient(colors: [Colors.cyan, Colors.blueAccent]),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              minimumSize: const Size(double.infinity, 55)),
          // FIXED: Ensure this is calling the function name exactly
          onPressed: loading ? null : () => saveAttendance(),
          child: loading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text("SAVE TODAY'S RECORDS",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // REUSABLE GLASS CONTAINER
  Widget _glassContainer({required Widget child, EdgeInsetsGeometry? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  void _showSnackBar(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}
