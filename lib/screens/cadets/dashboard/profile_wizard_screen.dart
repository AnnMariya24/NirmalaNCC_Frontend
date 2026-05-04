import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../../steps/cadet_core_step.dart';
import '../../../steps/personal_step.dart';
import '../../../steps/academic_step.dart';
import '../../../steps/bank_step.dart';
import '../../../steps/identity_step.dart';
import '../../../steps/medical_step.dart';
import '../../../steps/documents_step.dart';
import '../../../steps/declaration_step.dart';
import '../../../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProfileWizardScreen extends StatefulWidget {
  const ProfileWizardScreen({super.key});

  @override
  State<ProfileWizardScreen> createState() => _ProfileWizardScreenState();
}

class _ProfileWizardScreenState extends State<ProfileWizardScreen>
    with TickerProviderStateMixin {
  // Tactical Palette
  static const Color gunMetal = Color(0xFF1B1F1C);
  static const Color oliveDrab = Color(0xFF4B5320);
  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  int currentStep = 0;
  File? selectedImage;

  final steps = [
    "CADET CORE DETAILS",
    "PERSONAL DETAILS",
    "ACADEMIC DETAILS",
    "BANK DETAILS",
    "IDENTITY DETAILS",
    "MEDICAL DETAILS",
    "DOCUMENTS UPLOAD",
    "DECLARATION",
  ];

  final icons = [
    Icons.military_tech,
    Icons.person,
    Icons.school,
    Icons.account_balance,
    Icons.badge,
    Icons.health_and_safety,
    Icons.folder,
    Icons.gavel,
  ];

  final List<GlobalKey<FormState>> formKeys =
      List.generate(8, (_) => GlobalKey<FormState>());

  Map<int, Map<String, dynamic>> stepData = {};
  List<PlatformFile>? documentFiles;

  late AnimationController _animationController;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    loadDraft();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fade = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _animationController.forward();
  }

  void saveStepData(
    int step,
    Map<String, dynamic> data, {
    List<PlatformFile>? files,
  }) {
    stepData[step] = data;

    if (files != null) {
      documentFiles = files;
    }

    saveDraftLocally();
  }

  /// ✅ FIXED FUNCTION
  Future<void> saveDraftLocally() async {
    final prefs = await SharedPreferences.getInstance();

    Map<String, dynamic> safeMap = {};

    for (var entry in stepData.entries) {
      safeMap[entry.key.toString()] = entry.value;
    }

    await prefs.setString(
      "profile_wizard_draft",
      jsonEncode(safeMap),
    );
  }

  /// ✅ FIXED FUNCTION
  Future<void> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draft = prefs.getString("profile_wizard_draft");

    if (draft == null) return;

    final decoded = jsonDecode(draft);

    Map<int, Map<String, dynamic>> loadedData = {};

    decoded.forEach((key, value) {
      loadedData[int.parse(key)] = Map<String, dynamic>.from(value);
    });

    setState(() {
      stepData = loadedData;
    });
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("profile_wizard_draft");
  }

  Future<void> nextStep() async {
    if (!formKeys[currentStep].currentState!.validate()) {
      return;
    }

    final data = stepData[currentStep];

    if (data == null || data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete and save this section"),
        ),
      );
      return;
    }

    /// 🚀 DECLARATION STEP (NO API CALL)
    if (currentStep == 7) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          backgroundColor: Color(0xFF111827),
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text(
                "Redirecting to Dashboard...",
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      await clearDraft();

      if (!mounted) return;

      context.go('/dashboard');

      return;
    }

    /// 🔹 NORMAL STEPS API SUBMISSION
    final success = await ApiService.submitFullSection(
      step: currentStep,
      data: data,
      image: currentStep == 0 ? selectedImage : null,
      documents: currentStep == 6 ? documentFiles : null,
    );

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Submission failed. Try again."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Saved Successfully"),
        backgroundColor: Colors.green,
      ),
    );

    setState(() {
      currentStep++;
      _animationController.reset();
      _animationController.forward();
    });
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
        _animationController.reset();
        _animationController.forward();
      });
    }
  }

  Widget _getStepWidget() {
    switch (currentStep) {
      case 0:
        return CadetCoreStep(
          formKey: formKeys[0],
          onSaved: (d, image) {
            saveStepData(0, d);
            selectedImage = image;
          },
          initialData: stepData[0],
        );

      case 1:
        return PersonalStep(
          formKey: formKeys[1],
          initialData: stepData[1],
          onSaved: (d) => saveStepData(1, d),
        );

      case 2:
        return AcademicStep(
          formKey: formKeys[2],
          initialData: stepData[2],
          onSaved: (d) => saveStepData(2, d),
        );

      case 3:
        return BankStep(
          formKey: formKeys[3],
          initialData: stepData[3],
          onSaved: (d) => saveStepData(3, d),
        );

      case 4:
        return IdentityStep(
          formKey: formKeys[4],
          initialData: stepData[4],
          onSaved: (d) => saveStepData(4, d),
        );

      case 5:
        return MedicalStep(
          formKey: formKeys[5],
          initialData: stepData[5],
          onSaved: (d) => saveStepData(5, d),
        );

      case 6:
        return DocumentsStep(
          formKey: formKeys[6],
          initialData: stepData[6],
          onSaved: (d, files) => saveStepData(6, d, files: files),
        );

      case 7:
        return DeclarationStep(
          formKey: formKeys[7],
          initialData: stepData[7],
          onSaved: (d) => saveStepData(7, d),
        );

      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 950;

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: gunMetal,
        primaryColor: tacticalOrange,
      ),
      child: Scaffold(
        appBar: isDesktop ? null : _buildMobileAppBar(),
        body: isDesktop ? _buildDesktop() : _buildMobile(),
      ),
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      title: const Text(
        "MISSION: PROFILE SETUP",
        style: TextStyle(
            color: tacticalOrange,
            fontSize: 14,
            letterSpacing: 2,
            fontWeight: FontWeight.bold),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(6),
        child: LinearProgressIndicator(
          value: (currentStep + 1) / steps.length,
          backgroundColor: Colors.white10,
          valueColor: const AlwaysStoppedAnimation<Color>(tacticalOrange),
        ),
      ),
    );
  }

  Widget _buildDesktop() {
    return Row(
      children: [
        // TACTICAL SIDEBAR
        Container(
          width: 300,
          decoration: const BoxDecoration(
            color: Colors.black,
            border: Border(right: BorderSide(color: Colors.white10, width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("HQ COMMAND",
                        style: TextStyle(
                            color: tacticalOrange,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2)),
                    Text("ENROLLMENT PORTAL",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const Divider(color: Colors.white10, height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: steps.length,
                  itemBuilder: (_, index) {
                    bool active = index == currentStep;
                    bool completed = index < currentStep;
                    return _buildSidebarTile(index, active, completed);
                  },
                ),
              ),
            ],
          ),
        ),
        // MAIN CONTENT AREA
        Expanded(
          child: Container(
            color: gunMetal,
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: _buildStepContainer(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarTile(int index, bool active, bool completed) {
    return Container(
      color: active ? tacticalOrange.withOpacity(0.1) : Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            border: Border.all(
                color: active
                    ? tacticalOrange
                    : (completed ? oliveDrab : Colors.white24)),
            shape: BoxShape.rectangle,
            color: active
                ? tacticalOrange
                : (completed ? oliveDrab : Colors.transparent),
          ),
          child: Center(
            child: Icon(
              completed ? Icons.check : icons[index],
              size: 18,
              color: active ? Colors.black : Colors.white,
            ),
          ),
        ),
        title: Text(
          steps[index].toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active
                ? tacticalOrange
                : (completed ? Colors.white70 : Colors.white38),
          ),
        ),
        trailing: active
            ? const Icon(Icons.chevron_right, color: tacticalOrange)
            : null,
      ),
    );
  }

  Widget _buildMobile() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          color: Colors.black,
          child: Text(
            "PHASE ${currentStep + 1}: ${steps[currentStep]}",
            style: const TextStyle(
                color: desertSand,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 12),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: _buildStepContainer(),
          ),
        ),
      ],
    );
  }

  Widget _buildStepContainer() {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFF242924), // Slightly lighter tactical grey
              border: Border.all(color: Colors.white10),
            ),
            child: FadeTransition(
              opacity: _fade,
              child: _getStepWidget(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // NAVIGATION BAR
        Row(
          children: [
            if (currentStep > 0)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: const BeveledRectangleBorder(),
                    ),
                    onPressed: previousStep,
                    child:
                        const Text("BACK", style: TextStyle(letterSpacing: 1)),
                  ),
                ),
              ),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: tacticalOrange,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: const BeveledRectangleBorder(),
                  elevation: 0,
                ),
                onPressed: nextStep,
                child: Text(
                  currentStep == steps.length - 1
                      ? "FINALIZE SUBMISSION"
                      : "PROCEED TO NEXT PHASE",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final isDesktop = MediaQuery.of(context).size.width > 950;

  //   return Scaffold(
  //     backgroundColor: const Color(0xFF0B1220),
  //     body: isDesktop ? _buildDesktop() : _buildMobile(),
  //   );
  // }

  // Widget _buildDesktop() {
  //   return Row(
  //     children: [
  //       Container(
  //         width: 280,
  //         padding: const EdgeInsets.all(30),
  //         decoration: const BoxDecoration(
  //           gradient: LinearGradient(
  //             colors: [
  //               Color(0xFF111827),
  //               Color(0xFF1F2937),
  //             ],
  //           ),
  //         ),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             const Text(
  //               "Profile Setup",
  //               style: TextStyle(
  //                 color: Colors.white,
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             const SizedBox(height: 40),
  //             Expanded(
  //               child: ListView.builder(
  //                 itemCount: steps.length,
  //                 itemBuilder: (_, index) {
  //                   bool active = index == currentStep;

  //                   bool completed = index < currentStep;

  //                   return ListTile(
  //                     leading: CircleAvatar(
  //                       backgroundColor: completed
  //                           ? Colors.green
  //                           : active
  //                               ? Colors.blue
  //                               : Colors.grey.shade700,
  //                       child: Icon(
  //                         completed ? Icons.check : icons[index],
  //                         size: 16,
  //                         color: Colors.white,
  //                       ),
  //                     ),
  //                     title: Text(
  //                       steps[index],
  //                       style: TextStyle(
  //                         color: active ? Colors.white : Colors.white70,
  //                       ),
  //                     ),
  //                   );
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       Expanded(
  //         child: Padding(
  //           padding: const EdgeInsets.all(40),
  //           child: FadeTransition(
  //             opacity: _fade,
  //             child: SlideTransition(
  //               position: _slide,
  //               child: _glassContainer(),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildMobile() {
  //   return Column(
  //     children: [
  //       Container(
  //         padding: const EdgeInsets.all(20),
  //         color: const Color(0xFF111827),
  //         child: Column(
  //           children: [
  //             Text(
  //               steps[currentStep],
  //               style: const TextStyle(
  //                 color: Color.fromARGB(255, 242, 240, 240),
  //                 fontSize: 20,
  //                 fontWeight: FontWeight.bold,
  //                 fontFamily: 'times new roman',
  //                 fontStyle: FontStyle.italic,
  //               ),
  //             ),
  //             const SizedBox(height: 12),
  //             LinearProgressIndicator(
  //               value: (currentStep + 1) / steps.length,
  //             ),
  //           ],
  //         ),
  //       ),
  //       Expanded(
  //         child: Padding(
  //           padding: const EdgeInsets.all(20),
  //           child: FadeTransition(
  //             opacity: _fade,
  //             child: SlideTransition(
  //               position: _slide,
  //               child: _glassContainer(),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }
}
