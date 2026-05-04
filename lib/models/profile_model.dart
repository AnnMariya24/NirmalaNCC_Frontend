class ProfileModel {

  // ===== CADET PROFILE =====
  String? cadetNumber;
  String? wing;
  String? division;
  String? bloodGroup;
  bool previouslyInNcc = false;
  String? previousNccInstitution;
  String? previousNccCertificate;

  // ===== PERSONAL =====
  String? dateOfBirth;
  String? gender;
  String? address;
  String? district;
  String? state;
  String? pincode;
  String? religion;
  String? caste;
  String? identificationMark;
  String? parentName;
  String? emergencyContactName;
  String? emergencyContactNumber;

  // ===== ACADEMIC =====
  String? admissionNumber;
  String? universityRegisterNumber;
  String? course;
  String? department;
  int? semester;
  int? yearOfJoining;

  // ===== BANK =====
  String? accountHolderName;
  String? accountNumber;
  String? bankName;
  String? branch;
  String? ifscCode;

  // ===== IDENTITY =====
  String? aadhaarNumber;
  String? panNumber;

  // ===== MEDICAL =====
  double? heightCm;
  double? weightKg;
  double? chestNormalCm;
  double? chestExpandedCm;
  String? medicalConditions;
  bool medicallyFit = true;

  // ================= JSON METHODS =================

  Map<String, dynamic> cadetProfileJson() => {
    "cadet_number": cadetNumber,
    "wing": wing,
    "division": division,
    "blood_group": bloodGroup,
    "previously_in_ncc": previouslyInNcc,
    "previous_ncc_institution": previousNccInstitution,
    "previous_ncc_certificate": previousNccCertificate,
  };

  Map<String, dynamic> personalJson() => {
    "date_of_birth": dateOfBirth,
    "gender": gender,
    "address": address,
    "district": district,
    "state": state,
    "pincode": pincode,
    "religion": religion,
    "caste": caste,
    "identification_mark": identificationMark,
    "parent_name": parentName,
    "emergency_contact_name": emergencyContactName,
    "emergency_contact_number": emergencyContactNumber,
  };

  Map<String, dynamic> academicJson() => {
    "admission_number": admissionNumber,
    "university_register_number": universityRegisterNumber,
    "course": course,
    "department": department,
    "semester": semester,
    "year_of_joining": yearOfJoining,
  };

  Map<String, dynamic> bankJson() => {
    "account_holder_name": accountHolderName,
    "account_number": accountNumber,
    "bank_name": bankName,
    "branch": branch,
    "ifsc_code": ifscCode,
  };

  Map<String, dynamic> identityJson() => {
    "aadhaar_number": aadhaarNumber,
    "pan_number": panNumber,
  };

  Map<String, dynamic> medicalJson() => {
    "height_cm": heightCm,
    "weight_kg": weightKg,
    "chest_normal_cm": chestNormalCm,
    "chest_expanded_cm": chestExpandedCm,
    "medical_conditions": medicalConditions,
    "medically_fit": medicallyFit,
  };
}