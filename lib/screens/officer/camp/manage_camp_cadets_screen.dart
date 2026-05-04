import 'package:flutter/material.dart';
import '../../../services/camp_service.dart';

class ManageCampCadetsScreen extends StatefulWidget {

  final Map camp;

  const ManageCampCadetsScreen({
    super.key,
    required this.camp,
  });

  @override
  State<ManageCampCadetsScreen> createState() =>
      _ManageCampCadetsScreenState();
}

class _ManageCampCadetsScreenState
    extends State<ManageCampCadetsScreen> {

  List participants = [];
  bool loading = false;

////////////////////////////////////////////////////////////
// LOAD PARTICIPANTS
////////////////////////////////////////////////////////////

  Future<void> loadParticipants() async {

    setState(() {
      loading = true;
    });

    try {

      final data = await CampService.fetchParticipants(
        widget.camp["id"],
      );

      if (!mounted) return;

      setState(() {
        participants = data;
      });

    } catch (e) {

      print("LOAD PARTICIPANTS ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to load participants"),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

////////////////////////////////////////////////////////////
// UPDATE STATUS
////////////////////////////////////////////////////////////

  Future<void> updateStatus(
      int participationId,
      String status) async {

    try {

      await CampService.updateParticipationStatus(
        participationId,
        status,
      );

      loadParticipants();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Update failed"),
        ),
      );
    }
  }

////////////////////////////////////////////////////////////
// INIT
////////////////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadParticipants();
  }

////////////////////////////////////////////////////////////
// UI
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.camp["title"]),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : participants.isEmpty
              ? const Center(
                  child: Text("No participants"),
                )
              : ListView.builder(

                  itemCount: participants.length,

                  itemBuilder: (context, index) {

                    final cadet = participants[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),

                      child: ListTile(

                        leading:
                            const Icon(Icons.person),

                        title: Text(
                          cadet["cadet_name"] ?? "",
                        ),

                        subtitle: Text(
                          "Status: ${cadet["status"]}",
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

////////////////////////////////////////////////////////////
// APPROVE
////////////////////////////////////////////////////////////

                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () {

                                updateStatus(
                                  cadet["id"],
                                  "APPROVED",
                                );
                              },
                            ),

////////////////////////////////////////////////////////////
// REJECT
////////////////////////////////////////////////////////////

                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.red,
                              ),
                              onPressed: () {

                                updateStatus(
                                  cadet["id"],
                                  "REJECTED",
                                );
                              },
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