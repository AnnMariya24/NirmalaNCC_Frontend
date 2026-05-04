import 'package:flutter/material.dart';
import '../../../services/officer_service.dart';

class ApproveCadetsScreen extends StatefulWidget {
  const ApproveCadetsScreen({super.key});

  @override
  State<ApproveCadetsScreen> createState() => _ApproveCadetsScreenState();
}

class _ApproveCadetsScreenState extends State<ApproveCadetsScreen> {
  List cadets = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPendingCadets();
  }

  ////////////////////////////////////////////////////////////
  // LOAD PENDING CADETS
  ////////////////////////////////////////////////////////////

  Future<void> loadPendingCadets() async {
    final data = await OfficerService.fetchPendingCadets();

    if (!mounted) return;

    setState(() {
      cadets = data;
      loading = false;
    });
  }

  ////////////////////////////////////////////////////////////
  // APPROVE
  ////////////////////////////////////////////////////////////

  Future<void> approveCadet(int id) async {
    await OfficerService.approveCadet(id);

    loadPendingCadets();
  }

  ////////////////////////////////////////////////////////////
  // REJECT
  ////////////////////////////////////////////////////////////

  Future<void> rejectCadet(int id) async {
    await OfficerService.rejectCadet(id);

    loadPendingCadets();
  }

  ////////////////////////////////////////////////////////////
  // BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Approve Cadets"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : cadets.isEmpty
              ? const Center(child: Text("No pending cadets"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: cadets.length,
                  itemBuilder: (context, index) {
                    final cadet = cadets[index];

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        ////////////////////////////////////////////////////
                        // AVATAR
                        ////////////////////////////////////////////////////

                        leading: CircleAvatar(
                          backgroundColor: Colors.blueGrey,
                          child: Text(
                            cadet["name"][0],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        ////////////////////////////////////////////////////
                        // NAME + EMAIL
                        ////////////////////////////////////////////////////

                        title: Text(
                          cadet["name"] ?? "Unknown",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          cadet["email"] ?? "",
                        ),

                        ////////////////////////////////////////////////////
                        // ACTION BUTTONS
                        ////////////////////////////////////////////////////

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 28,
                              ),
                              onPressed: () => approveCadet(cadet["id"]),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                color: Colors.red,
                                size: 28,
                              ),
                              onPressed: () => rejectCadet(cadet["id"]),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
