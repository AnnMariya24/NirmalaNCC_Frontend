import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../services/material_service.dart';
import '../../../models/study_material.dart';
import '../../../widgets/material_list_view.dart';

class OfficerMaterialScreen extends StatefulWidget {
  const OfficerMaterialScreen({super.key});

  @override
  State<OfficerMaterialScreen> createState() => _OfficerMaterialScreenState();
}

class _OfficerMaterialScreenState extends State<OfficerMaterialScreen> {
  final TextEditingController _titleController = TextEditingController();
  final String _selectedCategory = 'COMMON';
  File? _selectedFile;
  List<StudyMaterial> _materials = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMaterials();
  }

  Future<void> _fetchMaterials() async {
    final data = await MaterialService.getMaterials();
    setState(() {
      _materials = data;
      _isLoading = false;
    });
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) setState(() => _selectedFile = File(result.files.single.path!));
  }

  Future<void> _handleUpload() async {
    if (_selectedFile == null || _titleController.text.isEmpty) return;
    
    bool success = await MaterialService.uploadStudyMaterial(
      title: _titleController.text,
      category: _selectedCategory,
      file: _selectedFile!,
    );

    if (success) {
      _titleController.clear();
      setState(() => _selectedFile = null);
      _fetchMaterials(); // Instant View Update
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text("Study Materials HQ"), backgroundColor: const Color(0xFF1E293B)),
      body: Column(
        children: [
          // Upload Section
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF1E293B),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(hintText: "Enter Material Title", hintStyle: TextStyle(color: Colors.white24)),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pickFile,
                        icon: const Icon(Icons.attach_file),
                        label: Text(_selectedFile == null ? "Pick PDF" : "File Ready"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _handleUpload,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
                      child: const Text("UPLOAD", style: TextStyle(color: Colors.black)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(alignment: Alignment.centerLeft, child: Text("RECENTLY UPLOADED", style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1))),
          ),
          Expanded(child: _isLoading ? const Center(child: CircularProgressIndicator()) : MaterialListView(materials: _materials, onRefresh: _fetchMaterials)),
        ],
      ),
    );
  }
}