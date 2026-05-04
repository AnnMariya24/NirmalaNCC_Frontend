import 'package:flutter/material.dart';
import 'package:ncc_app/services/officer_service.dart';
import 'view_full_cadets_screen.dart';
import 'approve_cadets_screen.dart';

class CadetManagementScreen extends StatefulWidget {
  const CadetManagementScreen({super.key});

  @override
  State<CadetManagementScreen> createState() =>
      _CadetManagementScreenState();
}

class _CadetManagementScreenState
    extends State<CadetManagementScreen> {

  Map stats = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  ////////////////////////////////////////////////////////////
  // LOAD DASHBOARD STATS
  ////////////////////////////////////////////////////////////

  Future<void> loadStats() async {

    final s = await OfficerService.fetchStats();

    if (!mounted) return;

    setState(() {
      stats = s;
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
        title: const Text("Cadet Management"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                children: [

                  //////////////////////////////////////////////////
                  // STATS CARDS
                  //////////////////////////////////////////////////

                  Row(
                    children: [

                      _statCard(
                        "Total Cadets",
                        stats["total_cadets"],
                        Icons.people,
                        Colors.blue,
                      ),

                      _statCard(
                        "Approved",
                        stats["approved_cadets"],
                        Icons.check_circle,
                        Colors.green,
                      ),

                      _statCard(
                        "Pending",
                        stats["pending_cadets"],
                        Icons.pending,
                        Colors.orange,
                      ),

                    ],
                  ),

                  const SizedBox(height: 30),

                  //////////////////////////////////////////////////
                  // ACTION BUTTONS
                  //////////////////////////////////////////////////

                  Expanded(
                    child: Column(
                      children: [

                        _actionCard(
                          title: "View Cadets",
                          subtitle:
                              "Browse cadets by training year, division and department",
                          icon: Icons.people_alt,
                          color: Colors.blue,
                          onTap: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ViewFullCadetsScreen(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        _actionCard(
                          title: "Approve Cadets",
                          subtitle:
                              "Approve or reject new cadet registrations",
                          icon: Icons.verified_user,
                          color: Colors.orange,
                          onTap: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ApproveCadetsScreen(),
                              ),
                            );
                          },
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
  // STAT CARD
  ////////////////////////////////////////////////////////////

  Widget _statCard(
      String title,
      value,
      IconData icon,
      Color color,
      ) {

    return Expanded(
      child: Card(

        elevation: 3,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(

            children: [

              Icon(icon, color: color),

              const SizedBox(height: 8),

              Text(
                value?.toString() ?? "0",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(title),

            ],
          ),
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  // ACTION CARD
  ////////////////////////////////////////////////////////////

  Widget _actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {

    return InkWell(

      onTap: onTap,

      child: Card(

        elevation: 4,

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Row(

            children: [

              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),

              const SizedBox(width: 20),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      subtitle,
                      style:
                          TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16),

            ],
          ),
        ),
      ),
    );
  }
}