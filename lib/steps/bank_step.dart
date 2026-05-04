import 'package:flutter/material.dart';

class BankStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const BankStep({
    super.key,
    required this.formKey,
    required this.onSaved,
    this.initialData,
  });

  @override
  State<BankStep> createState() => _BankStepState();
}

class _BankStepState extends State<BankStep> {
  // Tactical Palette

  static const Color tacticalOrange = Color(0xFFFF8C00);
  static const Color desertSand = Color(0xFFC2B280);

  final accountHolderController = TextEditingController();
  final accountNumberController = TextEditingController();
  final bankNameController = TextEditingController();
  final branchController = TextEditingController();
  final ifscController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant BankStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialData != oldWidget.initialData &&
        widget.initialData != null) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    accountHolderController.text = data["account_holder_name"] ?? "";
    accountNumberController.text = data["account_number"] ?? "";
    bankNameController.text = data["bank_name"] ?? "";
    branchController.text = data["branch"] ?? "";
    ifscController.text = data["ifsc_code"] ?? "";

    setState(() {});
  }

  @override
  void dispose() {
    accountHolderController.dispose();
    accountNumberController.dispose();
    bankNameController.dispose();
    branchController.dispose();
    ifscController.dispose();
    super.dispose();
  }

  void _saveStep() {
    if (widget.formKey.currentState!.validate()) {
      widget.onSaved({
        "account_holder_name": accountHolderController.text.trim(),
        "account_number": accountNumberController.text.trim(),
        "bank_name": bankNameController.text.trim(),
        "branch": branchController.text.trim(),
        "ifsc_code": ifscController.text.trim().toUpperCase(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          _buildSectionHeader("FINANCIAL DISBURSEMENT DATA"),
          const SizedBox(height: 25),

          _buildTextField(
            accountHolderController,
            "Account Holder Name",
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 20),

          _buildTextField(
            accountNumberController,
            "Account Number",
            keyboard: TextInputType.number,
            icon: Icons.account_balance_wallet_outlined,
            validator: (value) {
              if (value == null || value.isEmpty) return "REQUIRED";
              if (!RegExp(r'^[0-9]{9,18}$').hasMatch(value)) {
                return "INVALID ACCOUNT NUMBER";
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTextField(
            bankNameController,
            "Bank Name",
            icon: Icons.account_balance_outlined,
          ),
          const SizedBox(height: 20),

          _buildTextField(
            branchController,
            "Branch Office",
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 20),

          _buildTextField(
            ifscController,
            "IFSC Code",
            icon: Icons.password_outlined,
            validator: (value) {
              if (value == null || value.isEmpty) return "REQUIRED";
              if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$')
                  .hasMatch(value.toUpperCase())) {
                return "FORMAT: ABCD0123456";
              }
              return null;
            },
          ),

          const SizedBox(height: 40),

          // Tactical Save Button
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: _saveStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: tacticalOrange,
                foregroundColor: Colors.black,
                shape: const BeveledRectangleBorder(), // Sharp tactical corners
                elevation: 0,
              ),
              child: const Text(
                "VERIFY & SAVE CREDENTIALS",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: tacticalOrange),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: desertSand,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      style:
          const TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 1),
      cursorColor: tacticalOrange,
      decoration: InputDecoration(
        prefixIcon:
            icon != null ? Icon(icon, color: tacticalOrange, size: 20) : null,
        labelText: label.toUpperCase(),
        labelStyle: const TextStyle(
            color: Colors.white38, fontSize: 11, letterSpacing: 1),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white12),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: tacticalOrange),
          borderRadius: BorderRadius.zero,
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
      ),
      validator: validator ??
          (value) => (value == null || value.isEmpty) ? "REQUIRED" : null,
    );
  }
}
