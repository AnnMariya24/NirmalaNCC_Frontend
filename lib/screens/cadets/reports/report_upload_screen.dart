import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';

import '../../../services/report_service.dart';

class ReportUploadScreen extends StatefulWidget {
  const ReportUploadScreen({super.key});

  @override
  State<ReportUploadScreen> createState() => _ReportUploadScreenState();
}

class _ReportUploadScreenState extends State<ReportUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  DateTime _eventDate = DateTime.now();
  String _selectedType = 'EVENT';
  File? _selectedFile;
  bool _isUploading = false;
  String _fileName = "No file selected";

  final Color _accentColor = const Color(0xFF38BDF8);
  final Color _cardColor = const Color(0xFF1E293B);

  // Pick Document (PDF/DOC)
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        // Use the built-in 'name' property instead of splitting the path
        _fileName = result.files.single.name;
      });
      print("Picked: $_fileName");
    } else {
      // User canceled the picker
      print("No file selected");
    }
  }

  // The Pop-up Message
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: _cardColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text("Success", style: TextStyle(color: Colors.white)),
            ],
          ),
          content: const Text(
            "Report submitted and sent to the Officer for review.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK", style: TextStyle(color: _accentColor)),
            ),
          ],
        );
      },
    );
  }

// Clears the text fields and file selection
  void _resetForm() {
    setState(() {
      _titleController.clear();
      _locationController.clear();
      _selectedFile = null;
      _fileName = "No file selected";
      _eventDate = DateTime.now();
      _selectedType = 'EVENT';
    });
    _formKey.currentState?.reset();
  }

  // Submit to Backend
  Future<void> _handleUpload() async {
    if (!_formKey.currentState!.validate() || _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Complete all fields and select a file")));
      return;
    }

    setState(() => _isUploading = true);

    bool success = await ReportService.uploadReport(
      title: _titleController.text,
      reportType: _selectedType,
      location: _locationController.text,
      eventDate: DateFormat('yyyy-MM-dd').format(_eventDate),
      file: _selectedFile!,
    );

    setState(() => _isUploading = false);

    if (success) {
      // 1. Show the success pop-up
      _showSuccessDialog();

      // 2. Clear the form so it's ready for a new entry
      _resetForm();
    } else {
      // Show error if upload failed
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Upload failed. Please try again."),
          backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("New Activity Report"),
        backgroundColor: _cardColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInputGroup("Report Title", _titleController,
                  "e.g., Independence Day Parade"),
              const SizedBox(height: 15),
              _buildInputGroup("Event Location", _locationController,
                  "e.g., College Ground"),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildDatePicker()),
                  const SizedBox(width: 15),
                  Expanded(child: _buildTypeDropdown()),
                ],
              ),
              const SizedBox(height: 25),
              _buildFileZone(),
              const SizedBox(height: 35),
              _buildSubmitButton(),
              // ... existing Column children ...
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: () => _showReportsSheet(context),
                icon: Icon(Icons.history, color: _accentColor),
                label: Text("View Uploaded Reports",
                    style: TextStyle(color: _accentColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // UI Components
  Widget _buildInputGroup(
      String label, TextEditingController controller, String hint) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              color: Colors.white70, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: _cardColor,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
        validator: (v) => v!.isEmpty ? "Required" : null,
      ),
    ]);
  }

  Widget _buildDatePicker() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Event Date",
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      InkWell(
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: _eventDate,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
          );
          setState(() => _eventDate = picked!);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: _cardColor, borderRadius: BorderRadius.circular(12)),
          child: Text(DateFormat('dd MMM yyyy').format(_eventDate),
              style: const TextStyle(color: Colors.white)),
        ),
      ),
    ]);
  }

  Widget _buildTypeDropdown() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Report Type",
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: _cardColor, borderRadius: BorderRadius.circular(12)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedType,
            dropdownColor: _cardColor,
            isExpanded: true,
            items: ['ATTENDANCE', 'CAMP', 'EVENT', 'PERFORMANCE']
                .map((String value) {
              return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12)));
            }).toList(),
            onChanged: (v) => setState(() => _selectedType = v!),
          ),
        ),
      ),
    ]);
  }

  Widget _buildFileZone() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _selectedFile == null ? Colors.white10 : _accentColor,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              _selectedFile == null
                  ? Icons.cloud_upload_outlined
                  : Icons.description_rounded,
              size: 42,
              color: _selectedFile == null ? Colors.white38 : _accentColor,
            ),
            const SizedBox(height: 12),

            // The Filename Text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _fileName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _selectedFile == null ? Colors.white38 : Colors.white,
                  fontSize: 14,
                  fontWeight: _selectedFile == null
                      ? FontWeight.normal
                      : FontWeight.bold,
                ),
              ),
            ),

            // The Extension Badge (Only shows if file is selected)
            if (_selectedFile != null) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _fileName.split('.').last.toUpperCase(),
                  style: TextStyle(
                    color: _accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isUploading ? null : _handleUpload,
        style: ElevatedButton.styleFrom(
            backgroundColor: _accentColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
        child: _isUploading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("SUBMIT REPORT",
                style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showReportsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6, // Starts at 60% of screen
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Handle bar for dragging
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    height: 4,
                    width: 40,
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                  const Text("Uploaded Reports",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  Expanded(
                    child: FutureBuilder<List<dynamic>>(
                      future: ReportService
                          .getReports(), // You need to add this method to your service
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                              child: Text("No reports found",
                                  style: TextStyle(color: Colors.white38)));
                        }

                        return ListView.builder(
                          controller: scrollController, // Vital for dragging
                          itemCount: snapshot.data!.length,
                          itemBuilder: (context, index) {
                            var report = snapshot.data![index];
                            return _buildReportTile(report);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildReportTile(dynamic report) {
    return ListTile(
      leading: Icon(Icons.article, color: _accentColor),
      title: Text(report['title'], style: const TextStyle(color: Colors.white)),
      subtitle: Text("${report['report_type']} • ${report['event_date']}",
          style: const TextStyle(color: Colors.white38)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: report['status'] == 'APPROVED'
              ? Colors.green.withOpacity(0.2)
              : Colors.orange.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(report['status'],
            style: TextStyle(
                color: report['status'] == 'APPROVED'
                    ? Colors.green
                    : Colors.orange,
                fontSize: 10)),
      ),
    );
  }
}
