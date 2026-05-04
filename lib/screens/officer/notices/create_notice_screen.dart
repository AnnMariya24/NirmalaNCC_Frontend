import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:ui'; // Required for BackdropFilter (Blur effect)
import 'package:file_picker/file_picker.dart';
import '../../../services/notice_service.dart';
import 'manage_notice_screen.dart';

class CreateNoticeScreen extends StatefulWidget {
  const CreateNoticeScreen({super.key});

  @override
  State<CreateNoticeScreen> createState() => _CreateNoticeScreenState();
}

class _CreateNoticeScreenState extends State<CreateNoticeScreen> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();

  String priority = "LOW";
  String targetRole = "ALL";
  bool loading = false;
  File? attachmentFile;

  // ... Logic (pickFile & createNotice) remains identical ...
  Future<void> pickFile() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.path != null) {
      setState(() {
        attachmentFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> createNotice() async {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Title and message are required")));
      return;
    }
    setState(() {
      loading = true;
    });
    try {
      await NoticeService.createNotice(
        title: titleController.text,
        message: messageController.text,
        priority: priority,
        targetRole: targetRole,
        file: attachmentFile,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Notice created successfully")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to create notice")));
    }
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Deep Midnight Blue
      appBar: AppBar(
        title: const Text("Create Notice",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background Aesthetic Glows
          Positioned(
              top: -100,
              right: -50,
              child: _buildGlowCircle(Colors.blueAccent.withOpacity(0.2))),
          Positioned(
              bottom: -100,
              left: -50,
              child: _buildGlowCircle(Colors.purpleAccent.withOpacity(0.2))),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _glassContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle("General Information"),
                        const SizedBox(height: 15),
                        _customTextField(
                            titleController, "Notice Title", Icons.title),
                        const SizedBox(height: 20),
                        _customTextField(
                            messageController, "Message", Icons.message,
                            maxLines: 4),
                        const SizedBox(height: 25),
                        _buildSectionTitle("Settings"),
                        const SizedBox(height: 15),
                        _customDropdown(
                            "Priority",
                            priority,
                            ["LOW", "MEDIUM", "HIGH"],
                            (val) => setState(() => priority = val!)),
                        const SizedBox(height: 20),
                        _customDropdown(
                            "Target Role",
                            targetRole,
                            ["ALL", "CADET", "OFFICER"],
                            (val) => setState(() => targetRole = val!)),
                        const SizedBox(height: 25),
                        _buildAttachmentRow(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Action Buttons
                  _mainButton(
                    onPressed: loading ? null : createNotice,
                    label: "Publish Notice",
                    icon: Icons.send_rounded,
                    isLoading: loading,
                    color: Colors.blueAccent,
                  ),
                  const SizedBox(height: 15),
                  _mainButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ManageNoticeScreen())),
                    label: "Manage Existing",
                    icon: Icons.settings,
                    color: Colors.white10,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildGlowCircle(Color color) {
    return Container(
        height: 300,
        width: 300,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)
            ]));
  }

  Widget _glassContainer({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2));
  }

  Widget _customTextField(
      TextEditingController controller, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.blueAccent, size: 20),
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.blueAccent)),
      ),
    );
  }

  Widget _customDropdown(String label, String value, List<String> items,
      Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: const Color(0xFF1E293B),
      style: const TextStyle(color: Colors.white),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildAttachmentRow() {
    return InkWell(
      onTap: pickFile,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.attach_file, color: Colors.blueAccent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                attachmentFile == null
                    ? "Attach a file/document"
                    : attachmentFile!.path.split('/').last,
                style: TextStyle(
                    color: attachmentFile == null
                        ? Colors.white60
                        : Colors.blueAccent,
                    fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mainButton(
      {required VoidCallback? onPressed,
      required String label,
      required IconData icon,
      Color color = Colors.blueAccent,
      bool isLoading = false}) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: color == Colors.blueAccent
              ? [
                  BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10))
                ]
              : []),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        icon: isLoading ? const SizedBox.shrink() : Icon(icon),
        label: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class DashStyle {
  const DashStyle();
}
