import 'package:flutter/material.dart';
import '../../../services/notice_service.dart';

class EditNoticeScreen extends StatefulWidget {

  final Map notice;

  const EditNoticeScreen({super.key, required this.notice});

  @override
  State<EditNoticeScreen> createState() => _EditNoticeScreenState();
}

class _EditNoticeScreenState extends State<EditNoticeScreen> {

  late TextEditingController titleController;
  late TextEditingController messageController;

  String priority = "LOW";
  String targetRole = "ALL";

  bool loading = false;

////////////////////////////////////////////////////////////
/// INIT
////////////////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(text: widget.notice["title"]);

    messageController =
        TextEditingController(text: widget.notice["message"]);

    priority = widget.notice["priority"];
    targetRole = widget.notice["target_role"];
  }

////////////////////////////////////////////////////////////
/// UPDATE NOTICE
////////////////////////////////////////////////////////////

  Future<void> updateNotice() async {

    setState(() {
      loading = true;
    });

    try {

      await NoticeService.updateNotice(
        id: widget.notice["id"],
        title: titleController.text,
        message: messageController.text,
        priority: priority,
        targetRole: targetRole,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notice updated")),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
      );
    }

    setState(() {
      loading = false;
    });
  }

////////////////////////////////////////////////////////////
/// UI
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Edit Notice"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

////////////////////////////////////////////////////////////
/// TITLE
////////////////////////////////////////////////////////////

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Notice Title",
              ),
            ),

            const SizedBox(height: 10),

////////////////////////////////////////////////////////////
/// MESSAGE
////////////////////////////////////////////////////////////

            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Message",
              ),
            ),

            const SizedBox(height: 10),

////////////////////////////////////////////////////////////
/// PRIORITY
////////////////////////////////////////////////////////////

            DropdownButtonFormField(
              initialValue: priority,
              items: const [

                DropdownMenuItem(
                    value: "LOW",
                    child: Text("Low")
                ),

                DropdownMenuItem(
                    value: "MEDIUM",
                    child: Text("Medium")
                ),

                DropdownMenuItem(
                    value: "HIGH",
                    child: Text("High")
                ),

              ],
              onChanged: (value) {
                setState(() {
                  priority = value!;
                });
              },
              decoration:
              const InputDecoration(labelText: "Priority"),
            ),

            const SizedBox(height: 10),

////////////////////////////////////////////////////////////
/// TARGET ROLE
////////////////////////////////////////////////////////////

            DropdownButtonFormField(
              initialValue: targetRole,
              items: const [

                DropdownMenuItem(
                    value: "ALL",
                    child: Text("All Users")
                ),

                DropdownMenuItem(
                    value: "CADET",
                    child: Text("Cadets")
                ),

                DropdownMenuItem(
                    value: "OFFICER",
                    child: Text("Officers")
                ),

              ],
              onChanged: (value) {
                setState(() {
                  targetRole = value!;
                });
              },
              decoration:
              const InputDecoration(labelText: "Target Role"),
            ),

            const SizedBox(height: 25),

////////////////////////////////////////////////////////////
/// UPDATE BUTTON
////////////////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : updateNotice,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Update Notice"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}