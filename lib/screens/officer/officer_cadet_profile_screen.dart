import 'dart:ui';
import 'package:flutter/material.dart';

import '../../models/officer_cadet_model.dart';
import '../../services/profile_service.dart';

class OfficerCadetProfileScreen extends StatefulWidget {
  final int cadetId;

  const OfficerCadetProfileScreen({
    super.key,
    required this.cadetId,
  });

  @override
  State<OfficerCadetProfileScreen> createState() =>
      _OfficerCadetProfileScreenState();
}

class _OfficerCadetProfileScreenState extends State<OfficerCadetProfileScreen> {
  OfficerCadetModel? profile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCadet();
  }

  ////////////////////////////////////////////////////////////

  Future<void> loadCadet() async {
    final data = await ProfileService.fetchCadetProfile(widget.cadetId);

    if (!mounted) return;

    setState(() {
      profile = data;
      loading = false;
    });
  }

  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null) {
      return const Scaffold(
        body: Center(child: Text("Failed to load cadet")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadet Profile"),
      ),
      backgroundColor: const Color(0xFF0B1220),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            header(),
            const SizedBox(height: 20),
            cadetSection(),
            personalSection(),
            academicSection(),
            bankSection(),
            identitySection(),
            medicalSection(),
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  // HEADER
  ////////////////////////////////////////////////////////////

  Widget header() {
    final photo = profile!.profilePhoto;

    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey.shade800,
            backgroundImage: photo != null
                ? NetworkImage("https://nirmalancc-backend.onrender.com$photo")
                : null,
            child: photo == null
                ? const Icon(Icons.person, size: 50, color: Colors.white70)
                : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile!.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  profile!.email,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  // SECTION BUILDER
  ////////////////////////////////////////////////////////////

  Widget section(String title, IconData icon, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GlassCard(
        child: ExpansionTile(
          title: Row(
            children: [
              Icon(icon, color: Colors.blueAccent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          children: children,
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  // CADET INFO
  ////////////////////////////////////////////////////////////

  Widget cadetSection() {
    return section(
      "Cadet Information",
      Icons.military_tech,
      [
        row("Cadet Number", profile!.cadetNumber),
        row("Training Year", profile!.trainingYear.toString()),
        row("Wing", profile!.wing),
        row("Division", profile!.division),
        row("Blood Group", profile!.bloodGroup),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  // PERSONAL
  ////////////////////////////////////////////////////////////

  Widget personalSection() {
    final p = profile!.personalDetails;

    return section(
      "Personal Details",
      Icons.person,
      [
        row("Address", p?["address"]),
        row("District", p?["district"]),
        row("State", p?["state"]),
        row("Pincode", p?["pincode"]),
        row("Religion", p?["religion"]),
        row("Caste", p?["caste"]),
        row("Identification", p?["identification_mark"]),
        row("Parent Name", p?["parent_name"]),
        row("Emergency Name", p?["emergency_contact_name"]),
        row("Emergency Phone", p?["emergency_contact_number"]),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  // ACADEMIC
  ////////////////////////////////////////////////////////////

  Widget academicSection() {
    final a = profile!.academicDetails;

    return section(
      "Academic Details",
      Icons.school,
      [
        row("Course", a?["course"]),
        row("Department", a?["department"]),
        row("Semester", a?["semester"]?.toString()),
        row("Year of Joining", a?["year_of_joining"]?.toString()),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  // BANK
  ////////////////////////////////////////////////////////////

  Widget bankSection() {
    final b = profile!.bankDetails;

    return section(
      "Bank Details",
      Icons.account_balance,
      [
        row("Account Holder", b?["account_holder_name"]),
        row("Account Number", b?["account_number"]),
        row("Bank Name", b?["bank_name"]),
        row("Branch", b?["branch"]),
        row("IFSC", b?["ifsc_code"]),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  // IDENTITY
  ////////////////////////////////////////////////////////////

  Widget identitySection() {
    final i = profile!.identityDetails;

    return section(
      "Identity Details",
      Icons.badge,
      [
        row("Aadhaar", i?["aadhaar_number"]),
        row("PAN", i?["pan_number"]),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  // MEDICAL
  ////////////////////////////////////////////////////////////

  Widget medicalSection() {
    final m = profile!.medicalDetails;

    return section(
      "Medical Details",
      Icons.health_and_safety,
      [
        row("Height", m?["height_cm"]?.toString()),
        row("Weight", m?["weight_kg"]?.toString()),
      ],
    );
  }

  ////////////////////////////////////////////////////////////

  Widget row(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child:
                  Text(label, style: const TextStyle(color: Colors.white70))),
          Expanded(
              flex: 3,
              child: Text(value?.toString() ?? "-",
                  style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////////

class GlassCard extends StatelessWidget {
  final Widget child;

  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }
}
