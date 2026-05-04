import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class DocumentsStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>, List<PlatformFile>) onSaved;
  final Map<String, dynamic>? initialData;

  const DocumentsStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<DocumentsStep> createState() => _DocumentsStepState();
}

class _DocumentsStepState extends State<DocumentsStep> {
  // Tactical Palette
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);
  static const Color gunMetal = Color(0xFF1B1F1C);

  List<PlatformFile> selectedFiles = [];
  Map<String, String> fileTypes = {}; // filename -> document_type

  final documentTypes = [
    "Aadhaar Copy",
    "PAN Copy",
    "Photo",
    "Previous NCC Certificate",
    "Bonafide Certificate",
    "Other"
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant DocumentsStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;
    fileTypes = Map<String, String>.from(data);
    setState(() {});
  }

  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
    );

    if (result != null) {
      setState(() {
        selectedFiles.addAll(result.files);
      });
    }
  }

  void removeFile(String fileName) {
    setState(() {
      selectedFiles.removeWhere((f) => f.name == fileName);
      fileTypes.remove(fileName);
    });
  }

  void _saveStep() {
    if (selectedFiles.isEmpty) {
      _showWarning("UPLOAD AT LEAST ONE DOCUMENT");
      return;
    }

    for (var file in selectedFiles) {
      if (!fileTypes.containsKey(file.name)) {
        _showWarning("ASSIGN TYPE TO ALL UPLOADS");
        return;
      }
    }

    widget.onSaved(fileTypes, selectedFiles);
  }

  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(message,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("EVIDENCE & CREDENTIALS"),
          const SizedBox(height: 20),

          // Action Button: Upload
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: pickFiles,
              icon: const Icon(Icons.upload_file, size: 20),
              label: const Text("INITIALIZE FILE UPLOAD",
                  style: TextStyle(
                      letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: tacticalOrange,
                side: const BorderSide(color: tacticalOrange, width: 1.5),
                shape: const BeveledRectangleBorder(),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // File List
          Expanded(
            child: selectedFiles.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: selectedFiles.length,
                    itemBuilder: (_, index) {
                      final file = selectedFiles[index];
                      return _buildFileCard(file);
                    },
                  ),
          ),

          const SizedBox(height: 20),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _saveStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: tacticalOrange,
                foregroundColor: Colors.black,
                shape: const BeveledRectangleBorder(),
                elevation: 0,
              ),
              child: const Text("FINALIZE DOSSIER",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: tacticalOrange),
        const SizedBox(width: 8),
        Text(title.toUpperCase(),
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: desertSand)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 48, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 10),
          const Text("NO DOCUMENTS STAGED",
              style: TextStyle(
                  color: Colors.white24, letterSpacing: 1, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFileCard(PlatformFile file) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: const Border(left: BorderSide(color: tacticalOrange, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined,
                  color: desertSand, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  file.name.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      overflow: TextOverflow.ellipsis),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.redAccent, size: 20),
                onPressed: () => removeFile(file.name),
              )
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            dropdownColor: gunMetal,
            value: fileTypes[file.name],
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: _inputDecoration("DOCUMENT TYPE"),
            items: documentTypes
                .map((type) => DropdownMenuItem(
                    value: type, child: Text(type.toUpperCase())))
                .toList(),
            onChanged: (val) {
              setState(() => fileTypes[file.name] = val!);
            },
            validator: (value) => value == null ? "TYPE REQUIRED" : null,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
          color: tacticalOrange, fontSize: 10, letterSpacing: 1),
      filled: true,
      fillColor: Colors.black26,
      enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white12),
          borderRadius: BorderRadius.zero),
      focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
