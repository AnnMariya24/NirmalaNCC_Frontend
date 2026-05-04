import 'package:flutter/material.dart';
import '../../../services/rank_panel_service.dart';

class RankVacancyScreen extends StatefulWidget {
  const RankVacancyScreen({super.key});

  @override
  State<RankVacancyScreen> createState() => _RankVacancyScreenState();
}

class _RankVacancyScreenState extends State<RankVacancyScreen> {
  final _formKey = GlobalKey<FormState>();
  List ranks = [];
  List currentVacancies = [];

  // Track state for editing
  int? selectedRank;
  int? editingVacancyId;

  final yearController = TextEditingController(text: "2026");
  final vacancyController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadRanks();
    loadVacancies();
  }

  void loadRanks() async {
    final data = await RankPanelService.fetchRanks();
    setState(() => ranks = data);
  }

  void loadVacancies() async {
    try {
      final data =
          await RankPanelService.fetchVacancies(int.parse(yearController.text));
      setState(() => currentVacancies = data);
    } catch (e) {
      debugPrint("Error loading vacancies: $e");
    }
  }

  // When clicking Edit, we fill the form
  void _prepareEdit(Map<String, dynamic> item) {
    setState(() {
      editingVacancyId = item['id'];
      selectedRank = item['rank'];
      yearController.text = item['year'].toString();
      vacancyController.text = item['vacancy'].toString();
    });
    _showSnackBar("Editing ${item['rank_name']}", Colors.blue);
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Deletion"),
        content: const Text(
            "Remove this rank vacancy? This affects cadet assignments."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              bool success = await RankPanelService.deleteVacancy(id);
              if (success) {
                loadVacancies();
                _showSnackBar("Vacancy deleted", Colors.orange);
              }
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      // Logic: Since Django now uses update_or_create, we can use setVacancy for both.
      // But if we have a specific editingVacancyId, we use the UPDATE method to be safe.
      bool success;

      if (editingVacancyId != null) {
        success = await RankPanelService.updateVacancy(
          id: editingVacancyId!,
          vacancy: int.parse(vacancyController.text),
        );
      } else {
        success = await RankPanelService.setVacancy(
          rankId: selectedRank!,
          year: int.parse(yearController.text),
          vacancy: int.parse(vacancyController.text),
        );
      }

      if (success) {
        _showSnackBar("Allocation Saved Successfully ✅", Colors.green);
        resetForm();
        loadVacancies(); // Refresh list to see the updated slot number
      } else {
        _showErrorDialog("Operation failed. Try again.");
      }
    } catch (e) {
      _showErrorDialog("Connection error. Check backend.");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void resetForm() {
    setState(() {
      editingVacancyId = null;
      selectedRank = null;
      vacancyController.clear();
      // Keep the year as is for convenience
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vacancy Allocation"),
        actions: [
          if (editingVacancyId != null)
            IconButton(
                tooltip: "Cancel Edit",
                icon: const Icon(Icons.close),
                onPressed: resetForm)
        ],
      ),
      body: Column(
        children: [
          // --- FORM SECTION ---
          Container(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildHeader(editingVacancyId != null
                      ? "Edit Existing Quota"
                      : "Assign New Quota"),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<int>(
                    initialValue: selectedRank,
                    decoration:
                        _inputDecoration("Select Rank", Icons.military_tech),
                    items: ranks
                        .map((rank) => DropdownMenuItem<int>(
                              value: rank["id"],
                              child: Text(rank["name"]),
                            ))
                        .toList(),
                    // Disable rank change during edit to maintain data integrity
                    onChanged: editingVacancyId != null
                        ? null
                        : (val) => setState(() => selectedRank = val),
                    validator: (val) => val == null ? "Required" : null,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: yearController,
                          enabled:
                              editingVacancyId == null, // Lock year during edit
                          decoration:
                              _inputDecoration("Year", Icons.calendar_today),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            if (val.length == 4) loadVacancies();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: vacancyController,
                          decoration:
                              _inputDecoration("Total Slots", Icons.people),
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              (val == null || val.isEmpty) ? "Required" : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor:
                            isDark ? Colors.blueAccent : Colors.blue.shade900,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isLoading ? null : submit,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Text(
                              editingVacancyId != null
                                  ? "UPDATE QUOTA"
                                  : "SAVE ALLOCATION",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          // --- LIST SECTION ---
          Expanded(
            child: Container(
              color: isDark ? Colors.black12 : Colors.grey.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildHeader(
                        "Status: ${yearController.text} Academic Year"),
                  ),
                  Expanded(
                    child: currentVacancies.isEmpty
                        ? const Center(
                            child: Text("No records found for this year."))
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: currentVacancies.length,
                            itemBuilder: (context, index) {
                              final item = currentVacancies[index];
                              return Card(
                                elevation: 1,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        Colors.blueAccent.withOpacity(0.1),
                                    child: const Icon(Icons.military_tech,
                                        color: Colors.blueAccent, size: 20),
                                  ),
                                  title: Text(
                                      "${item['rank_name']} - ${item['vacancy']}", // "SUO - 1" Format
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                      "Slots Allocated for ${item['year']}"),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined,
                                            color: Colors.blue, size: 20),
                                        onPressed: () => _prepareEdit(item),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.redAccent, size: 20),
                                        onPressed: () =>
                                            _confirmDelete(item['id']),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Reusable Parts ---
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Theme.of(context).cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _buildHeader(String title) {
    return Text(title.toUpperCase(),
        style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
            color: Colors.grey,
            letterSpacing: 1.2));
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating));
  }

  void _showErrorDialog(String msg) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text("System Alert"),
                content: Text(msg),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("OK"))
                ]));
  }

  
}
