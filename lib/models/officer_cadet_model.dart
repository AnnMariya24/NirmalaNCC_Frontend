class OfficerCadetModel {

  final int id;
  final String name;
  final String email;

  final String cadetNumber;
  final int trainingYear;
  final String wing;
  final String division;
  final String bloodGroup;

  final String? profilePhoto;

  final bool previouslyInNcc;
  final String? previousNccInstitution;
  final String? previousNccCertificate;

  final bool isApproved;

  final Map<String, dynamic>? personalDetails;
  final Map<String, dynamic>? academicDetails;
  final Map<String, dynamic>? bankDetails;
  final Map<String, dynamic>? identityDetails;
  final Map<String, dynamic>? medicalDetails;

  OfficerCadetModel({
    required this.id,
    required this.name,
    required this.email,
    required this.cadetNumber,
    required this.trainingYear,
    required this.wing,
    required this.division,
    required this.bloodGroup,
    required this.profilePhoto,
    required this.previouslyInNcc,
    required this.previousNccInstitution,
    required this.previousNccCertificate,
    required this.isApproved,
    this.personalDetails,
    this.academicDetails,
    this.bankDetails,
    this.identityDetails,
    this.medicalDetails,
  });

  factory OfficerCadetModel.fromJson(Map<String, dynamic> json) {

    return OfficerCadetModel(

      id: json["id"],

      name: json["name"] ?? "",
      email: json["email"] ?? "",

      cadetNumber: json["cadet_number"] ?? "",
      trainingYear: json["training_year"] ?? 0,
      wing: json["wing"] ?? "",
      division: json["division"] ?? "",
      bloodGroup: json["blood_group"] ?? "",

      profilePhoto: json["profile_photo"],

      previouslyInNcc: json["previously_in_ncc"] ?? false,
      previousNccInstitution: json["previous_ncc_institution"],
      previousNccCertificate: json["previous_ncc_certificate"],

      isApproved: json["is_approved"] ?? false,

      personalDetails: json["personal_details"],
      academicDetails: json["academic_details"],
      bankDetails: json["bank_details"],
      identityDetails: json["identity_details"],
      medicalDetails: json["medical_details"],
    );
  }
}