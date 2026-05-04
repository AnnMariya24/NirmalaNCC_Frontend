import 'package:flutter/material.dart';
import '../../../models/full_profile_model.dart';
import '../../../services/profile_service.dart';
import '../../../config/api_config.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  FullProfileModel? profile;
  bool loading = true;
  // Tracks which specific section is in edit mode
  Map<String, bool> isEditingSection = {};
  final Map<String, TextEditingController> controllers = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    // Clean up controllers to prevent memory leaks
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.fetchFullProfile();
    if (!mounted) return;
    if (data != null) {
      setState(() {
        profile = data;
        _initControllers(data);
        loading = false;
      });
    }
  }

  void _initControllers(FullProfileModel data) {
    // Personal
    controllers['dob'] =
        TextEditingController(text: data.personalDetails?.dateOfBirth);
    controllers['address'] =
        TextEditingController(text: data.personalDetails?.address);
    controllers['pincode'] =
        TextEditingController(text: data.personalDetails?.pincode);
    controllers['ident_mark'] =
        TextEditingController(text: data.personalDetails?.identificationMark);
    controllers['parent'] =
        TextEditingController(text: data.personalDetails?.parentName);
    controllers['e_contact_name'] =
        TextEditingController(text: data.personalDetails?.emergencyContactName);
    controllers['e_contact_num'] = TextEditingController(
        text: data.personalDetails?.emergencyContactNumber);

    // Academic
    controllers['univ_reg'] = TextEditingController(
        text: data.academicDetails?.universityRegisterNumber);
    controllers['adm_no'] =
        TextEditingController(text: data.academicDetails?.admissionNumber);

    // Bank
    controllers['acc_holder'] =
        TextEditingController(text: data.bankDetails?.accountHolder);
    controllers['acc_no'] =
        TextEditingController(text: data.bankDetails?.accountNumber);
    controllers['ifsc'] =
        TextEditingController(text: data.bankDetails?.ifscCode);
    controllers['branch'] =
        TextEditingController(text: data.bankDetails?.branch);

    // Identity
    controllers['aadhaar'] =
        TextEditingController(text: data.identityDetails?.aadhaar);
    controllers['pan'] = TextEditingController(text: data.identityDetails?.pan);

    // Medical
    controllers['height'] =
        TextEditingController(text: data.medicalDetails?.height?.toString());
    controllers['weight'] =
        TextEditingController(text: data.medicalDetails?.weight?.toString());
    controllers['chest_n'] = TextEditingController(
        text: data.medicalDetails?.chestNormal?.toString());
    controllers['chest_e'] = TextEditingController(
        text: data.medicalDetails?.chestExpanded?.toString());
  }

  Future<void> _saveSection(
      String sectionKey,
      Future<bool> Function(Map<String, dynamic>) updateFn,
      Map<String, dynamic> data) async {
    setState(() => loading = true);
    final success = await updateFn(data);
    if (success) {
      await _loadProfile();
      setState(() => isEditingSection[sectionKey] = false);
    } else {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Failed to update section. Check connection.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool canEditGlobal = profile?.editStatus.canEdit ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFF0A120E),
      appBar: AppBar(
        title: const Text("Detailed Profile",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildHeader(),
                  _buildSection("Cadet Core", "core",
                      canEdit: false,
                      children: [
                        _staticTile("Cadet Number",
                            profile?.cadetProfile?.cadetNumber ?? "N/A"),
                        _staticTile("Wing / Division",
                            "${profile?.cadetProfile?.wing} / ${profile?.cadetProfile?.division}"),
                        _staticTile("Blood Group",
                            profile?.cadetProfile?.bloodGroup ?? "N/A"),
                        _staticTile(
                            "Previous NCC",
                            profile?.cadetProfile?.previouslyInNcc == true
                                ? "Yes"
                                : "No"),
                      ]),
                  _buildSection("Personal Details", "personal",
                      canEdit: canEditGlobal,
                      onSave: () => _saveSection("personal",
                              ProfileService.updatePersonalDetails, {
                            "address": controllers['address']?.text,
                            "pincode": controllers['pincode']?.text,
                            "parent_name": controllers['parent']?.text,
                            "emergency_contact_name":
                                controllers['e_contact_name']?.text,
                            "emergency_contact_number":
                                controllers['e_contact_num']?.text,
                          }),
                      children: [
                        _editableTile(
                            "Address", controllers['address']!, "personal"),
                        _editableTile(
                            "Pincode", controllers['pincode']!, "personal"),
                        _editableTile("Parent/Guardian", controllers['parent']!,
                            "personal"),
                        _editableTile("Emergency Contact Name",
                            controllers['e_contact_name']!, "personal"),
                        _editableTile("Emergency Contact No",
                            controllers['e_contact_num']!, "personal"),
                        _staticTile("Gender",
                            profile?.personalDetails?.gender ?? "N/A"),
                      ]),
                  _buildSection("Academic Details", "academic",
                      canEdit: canEditGlobal,
                      onSave: () => _saveSection("academic",
                              ProfileService.updateAcademicDetails, {
                            "university_register_number":
                                controllers['univ_reg']?.text,
                            "admission_number": controllers['adm_no']?.text,
                          }),
                      children: [
                        _editableTile("Univ Register No",
                            controllers['univ_reg']!, "academic"),
                        _editableTile(
                            "Admission No", controllers['adm_no']!, "academic"),
                        _staticTile("Course",
                            "${profile?.academicDetails?.course} (${profile?.academicDetails?.semester} Sem)"),
                        _staticTile("Department",
                            profile?.academicDetails?.department ?? "N/A"),
                      ]),
                  _buildSection("Bank Details", "bank",
                      canEdit: canEditGlobal,
                      onSave: () => _saveSection(
                              "bank", ProfileService.updateBankDetails, {
                            "account_holder_name":
                                controllers['acc_holder']?.text,
                            "account_number": controllers['acc_no']?.text,
                            "ifsc_code": controllers['ifsc']?.text,
                            "branch": controllers['branch']?.text,
                          }),
                      children: [
                        _editableTile("Account Holder",
                            controllers['acc_holder']!, "bank"),
                        _editableTile(
                            "Account Number", controllers['acc_no']!, "bank"),
                        _editableTile(
                            "IFSC Code", controllers['ifsc']!, "bank"),
                        _editableTile("Branch", controllers['branch']!, "bank"),
                      ]),
                  _buildSection("Identity Verification", "identity",
                      canEdit: canEditGlobal,
                      onSave: () => _saveSection("identity",
                              ProfileService.updateIdentityDetails, {
                            "aadhaar_number": controllers['aadhaar']?.text,
                            "pan_number": controllers['pan']?.text,
                          }),
                      children: [
                        _editableTile("Aadhaar Number", controllers['aadhaar']!,
                            "identity"),
                        _editableTile(
                            "PAN Number", controllers['pan']!, "identity"),
                      ]),
                  _buildSection("Medical Details", "medical",
                      canEdit: canEditGlobal,
                      onSave: () => _saveSection(
                              "medical", ProfileService.updateMedicalDetails, {
                            "height_cm": controllers['height']?.text,
                            "weight_kg": controllers['weight']?.text,
                            "chest_normal_cm": controllers['chest_n']?.text,
                            "chest_expanded_cm": controllers['chest_e']?.text,
                          }),
                      children: [
                        _editableTile(
                            "Height (cm)", controllers['height']!, "medical"),
                        _editableTile(
                            "Weight (kg)", controllers['weight']!, "medical"),
                        _editableTile("Chest Normal (cm)",
                            controllers['chest_n']!, "medical"),
                        _editableTile("Chest Expanded (cm)",
                            controllers['chest_e']!, "medical"),
                        _staticTile(
                            "Medical Fitness",
                            profile?.medicalDetails?.medicallyFit == true
                                ? "Fit"
                                : "Unfit"),
                      ]),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, String key,
      {required bool canEdit,
      VoidCallback? onSave,
      required List<Widget> children}) {
    bool isEditing = isEditingSection[key] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEditing
              ? const Color(0xFFD4AF37).withOpacity(0.5)
              : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
              if (canEdit)
                IconButton(
                  icon: Icon(isEditing ? Icons.check_circle : Icons.edit_note,
                      color: isEditing ? Colors.greenAccent : Colors.white70,
                      size: 24),
                  onPressed: () {
                    if (isEditing) {
                      onSave!();
                    } else {
                      setState(() => isEditingSection[key] = true);
                    }
                  },
                ),
            ],
          ),
          const Divider(color: Colors.white10),
          ...children,
        ],
      ),
    );
  }

  Widget _editableTile(
      String label, TextEditingController ctrl, String sectionKey) {
    bool isEditing = isEditingSection[sectionKey] ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style: const TextStyle(color: Colors.white54, fontSize: 13))),
          Expanded(
            flex: 3,
            child: isEditing
                ? TextField(
                    controller: ctrl,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      isDense: true,
                      enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFFD4AF37))),
                    ),
                  )
                : Text(
                    ctrl.text.isEmpty ? "Not set" : ctrl.text,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    textAlign: TextAlign.right,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _staticTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    String? photoPath = profile?.cadetProfile?.profilePhoto;
    // Constructs the URL safely by using mediaUrl from ApiConfig
    String fullImageUrl = (photoPath != null && photoPath.isNotEmpty)
        ? "${ApiConfig.mediaUrl}${photoPath.startsWith('/') ? '' : '/'}$photoPath"
        : "";

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white10,
          backgroundImage:
              fullImageUrl.isNotEmpty ? NetworkImage(fullImageUrl) : null,
          child: fullImageUrl.isEmpty
              ? const Icon(Icons.person, size: 50, color: Colors.white24)
              : null,
        ),
        const SizedBox(height: 10),
        Text(profile?.identity.name ?? "Cadet",
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
      ],
    );
  }
}
