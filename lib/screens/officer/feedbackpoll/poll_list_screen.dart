import 'package:flutter/material.dart';
import '../../../models/pollfeedback_model.dart';
import '../../../services/pollfeedback_service.dart';
import 'create_poll_screen.dart'; // Ensure this import exists

class PollListScreen extends StatefulWidget {
  const PollListScreen({super.key});

  @override
  State<PollListScreen> createState() => _PollListScreenState();
}

class _PollListScreenState extends State<PollListScreen> {
  List<Poll> polls = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPolls();
  }

  Future<void> loadPolls() async {
    setState(() => loading = true);
    try {
      final data = await EngagementService.fetchPolls();
      setState(() {
        polls = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      _showSnackBar("Error loading polls: $e");
    }
  }

  // --- DELETE LOGIC ---
  Future<void> _deletePoll(int id) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Poll?"),
        content: const Text(
            "This will permanently remove the poll and all its votes."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await EngagementService.deletePoll(id);
        setState(() => polls.removeWhere((p) => p.id == id));
        _showSnackBar("Poll deleted");
      } catch (e) {
        _showSnackBar("Failed to delete poll");
      }
    }
  }

  // --- UPDATE LOGIC ---
  void _editPoll(Poll poll) {
    final controller = TextEditingController(text: poll.question);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Update Question"),
        content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: "Question")),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              try {
                await EngagementService.updatePoll(poll.id, controller.text);
                Navigator.pop(ctx);
                loadPolls(); // Refresh list
              } catch (e) {
                _showSnackBar("Update failed");
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Unit Poll Management"),
        actions: [
          IconButton(onPressed: loadPolls, icon: const Icon(Icons.refresh))
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : polls.isEmpty
              ? const Center(child: Text("No active polls found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: polls.length,
                  itemBuilder: (context, index) {
                    final poll = polls[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.poll)),
                        title: Text(poll.question,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            "${poll.options.length} options • ${poll.isActive ? 'Active' : 'Inactive'}"),

                        // THIS IS THE PART THAT ADDS THE OPTIONS
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editPoll(poll);
                            } else if (value == 'delete') {
                              _deletePoll(poll.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(children: [
                                Icon(Icons.edit, size: 20),
                                SizedBox(width: 8),
                                Text("Edit")
                              ]),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [
                                Icon(Icons.delete, color: Colors.red, size: 20),
                                SizedBox(width: 8),
                                Text("Delete",
                                    style: TextStyle(color: Colors.red))
                              ]),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePollScreen()),
          );
          if (result == true) loadPolls();
        },
      ),
    );
  }
}
