class FullProfileModel {
  final Identity identity;
  final CadetProfile? cadetProfile;
  final PersonalDetails? personalDetails;
  final AcademicDetails? academicDetails;
  final BankDetails? bankDetails;
  final IdentityDetails? identityDetails;
  final MedicalDetails? medicalDetails;
  final EditStatus editStatus;

  FullProfileModel({
    required this.identity,
    required this.cadetProfile,
    required this.personalDetails,
    required this.academicDetails,
    required this.bankDetails,
    required this.identityDetails,
    required this.medicalDetails,
    required this.editStatus,
  });

  factory FullProfileModel.fromJson(Map<String, dynamic> json) {
    return FullProfileModel(
      identity: Identity.fromJson(json['identity']),
      cadetProfile: json['cadet_profile'] != null
          ? CadetProfile.fromJson(json['cadet_profile'])
          : null,
      personalDetails: json['personal_details'] != null
          ? PersonalDetails.fromJson(json['personal_details'])
          : null,
      academicDetails: json['academic_details'] != null
          ? AcademicDetails.fromJson(json['academic_details'])
          : null,
      bankDetails: json['bank_details'] != null
          ? BankDetails.fromJson(json['bank_details'])
          : null,
      identityDetails: json['identity_details'] != null
          ? IdentityDetails.fromJson(json['identity_details'])
          : null,
      medicalDetails: json['medical_details'] != null
          ? MedicalDetails.fromJson(json['medical_details'])
          : null,
      editStatus: EditStatus.fromJson(json['edit_status']),
    );
  }
}

//////////////////////////////////////////////////////
// IDENTITY
//////////////////////////////////////////////////////

class Identity {
  final String name;
  final String email;
  final bool profileCompleted;

  Identity({
    required this.name,
    required this.email,
    required this.profileCompleted,
  });

  factory Identity.fromJson(Map<String, dynamic> json) {
    return Identity(
      name: json['name'] ?? "",
      email: json['email'] ?? "",
      profileCompleted: json['profile_completed'] ?? false,
    );
  }
}

//////////////////////////////////////////////////////
// CADET PROFILE
//////////////////////////////////////////////////////

class CadetProfile {
  final String cadetNumber;
  final String wing;
  final String division;
  final String bloodGroup;
  final String? profilePhoto;
  final bool previouslyInNcc;
  final String? previousInstitution;
  final String? previousCertificate;

  CadetProfile({
    required this.cadetNumber,
    required this.wing,
    required this.division,
    required this.bloodGroup,
    required this.profilePhoto,
    required this.previouslyInNcc,
    required this.previousInstitution,
    required this.previousCertificate,
  });

  factory CadetProfile.fromJson(Map<String, dynamic> json) {
    return CadetProfile(
      cadetNumber: json['cadet_number'] ?? "",
      wing: json['wing'] ?? "",
      division: json['division'] ?? "",
      bloodGroup: json['blood_group'] ?? "",
      profilePhoto: json['profile_photo'],
      previouslyInNcc: json['previously_in_ncc'] ?? false,
      previousInstitution: json['previous_ncc_institution'],
      previousCertificate: json['previous_ncc_certificate'],
    );
  }
}

//////////////////////////////////////////////////////
// PERSONAL DETAILS
//////////////////////////////////////////////////////
class PersonalDetails {
  final String? dateOfBirth;
  final String? gender;
  final String? address;
  final String? district;
  final String? state;
  final String? pincode;
  final String? religion;
  final String? caste;
  final String? identificationMark;
  final String? parentName;
  final String? emergencyContactName;
  final String? emergencyContactNumber;

  PersonalDetails({
    this.dateOfBirth,
    this.gender,
    this.address,
    this.district,
    this.state,
    this.pincode,
    this.religion,
    this.caste,
    this.identificationMark,
    this.parentName,
    this.emergencyContactName,
    this.emergencyContactNumber,
  });

  factory PersonalDetails.fromJson(Map<String, dynamic> json) {
    return PersonalDetails(
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
      address: json['address'],
      district: json['district'],
      state: json['state'],
      pincode: json['pincode'],
      religion: json['religion'],
      caste: json['caste'],
      identificationMark: json['identification_mark'],
      parentName: json['parent_name'],
      emergencyContactName: json['emergency_contact_name'],
      emergencyContactNumber: json['emergency_contact_number'],
    );
  }
}

//////////////////////////////////////////////////////
// ACADEMIC DETAILS
//////////////////////////////////////////////////////
class AcademicDetails {
  final String? admissionNumber;
  final String? universityRegisterNumber;
  final String? course;
  final String? department;
  final int? semester;
  final int? yearOfJoining;

  AcademicDetails({
    this.admissionNumber,
    this.universityRegisterNumber,
    this.course,
    this.department,
    this.semester,
    this.yearOfJoining,
  });

  factory AcademicDetails.fromJson(Map<String, dynamic> json) {
    return AcademicDetails(
      admissionNumber: json['admission_number'],
      universityRegisterNumber: json['university_register_number'],
      course: json['course'],
      department: json['department'],
      semester: json['semester'],
      yearOfJoining: json['year_of_joining'],
    );
  }
}
//////////////////////////////////////////////////////
// BANK DETAILS
//////////////////////////////////////////////////////
class BankDetails {
  final String? accountHolder;
  final String? accountNumber;
  final String? bankName;
  final String? branch;
  final String? ifscCode;

  BankDetails({
    this.accountHolder,
    this.accountNumber,
    this.bankName,
    this.branch,
    this.ifscCode,
  });

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountHolder: json['account_holder_name'],
      accountNumber: json['account_number'],
      bankName: json['bank_name'],
      branch: json['branch'],
      ifscCode: json['ifsc_code'],
    );
  }
}

//////////////////////////////////////////////////////
// IDENTITY DETAILS
//////////////////////////////////////////////////////

class IdentityDetails {
  final String? aadhaar;
  final String? pan;

  IdentityDetails({
    this.aadhaar,
    this.pan,
  });

  factory IdentityDetails.fromJson(Map<String, dynamic> json) {
    return IdentityDetails(
      aadhaar: json['aadhaar_number'],
      pan: json['pan_number'],
    );
  }
}

//////////////////////////////////////////////////////
// MEDICAL DETAILS
//////////////////////////////////////////////////////

class MedicalDetails {
  final double? height;
  final double? weight;
  final double? chestNormal;
  final double? chestExpanded;
  final String? medicalConditions;
  final bool? medicallyFit;

  MedicalDetails({
    this.height,
    this.weight,
    this.chestNormal,
    this.chestExpanded,
    this.medicalConditions,
    this.medicallyFit,
  });

  factory MedicalDetails.fromJson(Map<String, dynamic> json) {
    return MedicalDetails(
      height: json['height_cm'] != null
          ? double.tryParse(json['height_cm'].toString())
          : null,
      weight: json['weight_kg'] != null
          ? double.tryParse(json['weight_kg'].toString())
          : null,
      chestNormal: json['chest_normal_cm'] != null
          ? double.tryParse(json['chest_normal_cm'].toString())
          : null,
      chestExpanded: json['chest_expanded_cm'] != null
          ? double.tryParse(json['chest_expanded_cm'].toString())
          : null,
      medicalConditions: json['medical_conditions'],
      medicallyFit: json['medically_fit'],
    );
  }
}
//////////////////////////////////////////////////////
// EDIT STATUS
//////////////////////////////////////////////////////

class EditStatus {
  final bool canEdit;
  final String? editableUntil;

  EditStatus({
    required this.canEdit,
    required this.editableUntil,
  });

  factory EditStatus.fromJson(Map<String, dynamic> json) {
    return EditStatus(
      canEdit: json['can_edit'] ?? false,
      editableUntil: json['editable_until'],
    );
  }
}