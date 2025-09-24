class ContactModel {
  final String id;
  final String name;
  final String company;
  final String address;
  final String phone;
  final String email;
  final String areaOfInterest;
  final String comments;
  final DateTime createdAt;

  ContactModel({
    required this.id,
    required this.name,
    required this.company,
    required this.address,
    required this.phone,
    required this.email,
    required this.areaOfInterest,
    required this.comments,
    required this.createdAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'],
      name: json['name'],
      company: json['company'],
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      areaOfInterest: json['areaOfInterest'],
      comments: json['comments'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'address': address,
      'phone': phone,
      'email': email,
      'areaOfInterest': areaOfInterest,
      'comments': comments,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// public class ComexVisitor
// {
//   public string? Name { get; set; }
// public string? Company { get; set; }
// public string? Designation { get; set; }
// public string? Email  { get; set; }
// public string? Phone { get; set; }
// public int? ComexMasterId { get; set; }
// public string? Comments { get; set; }
// public string? ComexId { get; set; }
// public string? Areaofint { get; set; }
// }

class ComexVisitor {
  int? visitorId;
  String? visitorName;
  String? companyName;
  String? designation;
  String? email;
  String? phoneNumber;
  int? comexMasterId;
  String? comments;
  String? comexId;
  int? areaofint;
  String? interestDesc;
  String? addressofAttendee;
  DateTime? registeredDate;

  ComexVisitor({
    this.visitorId,
    this.visitorName,
    this.companyName,
    this.designation,
    this.email,
    this.phoneNumber,
    this.comexMasterId,
    this.comments,
    this.comexId,
    this.areaofint,
    this.interestDesc,
    this.addressofAttendee,
    this.registeredDate,
  });

  ComexVisitor.fromJson(Map<String, dynamic> json) {
    visitorId = json['VisitorId'];
    visitorName = json['VisitorName'];
    companyName = json['CompanyName'];
    designation = json['Designation'];
    email = json['Email'];
    phoneNumber = json['PhoneNumber'];
    comexMasterId = json['ComexMasterId'] != null ? json['ComexMasterId'] as int : null;
    comments = json['Comments'];
    comexId = json['ComexId'];
    areaofint = json['Areaofint'];
    interestDesc = json['InterestDesc'];
    addressofAttendee = json['AddressofAttendee'];
    registeredDate = json['RegisteredDate'] != null ? DateTime.tryParse(json['RegisteredDate']) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'VisitorId': visitorId,
      'VisitorName': visitorName,
      'CompanyName': companyName,
      'Designation': designation,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'ComexMasterId': comexMasterId,
      'Comments': comments,
      'ComexId': comexId,
      'Areaofint': areaofint,
      'InterestDesc': interestDesc,
      'AddressofAttendee': addressofAttendee,
      'RegisteredDate': registeredDate?.toIso8601String(),
    };
  }
}

class Interest {
  final int id;
  final String description;

  Interest({required this.id, required this.description});

  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      id: json['ID'] as int,
      description: json['INTEREST_DESC'] as String,
    );
  }
}