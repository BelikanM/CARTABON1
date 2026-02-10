class UserProfile {
  int id;
  String name;
  String surname;
  String phone;
  String photoUrl;
  DateTime birthDate;
  String cell;
  String address;
  String status;

  UserProfile({
    required this.id,
    required this.name,
    required this.surname,
    required this.phone,
    required this.photoUrl,
    required this.birthDate,
    required this.cell,
    required this.address,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'surname': surname,
      'phone': phone,
      'photoUrl': photoUrl,
      'birthDate': birthDate.toIso8601String(),
      'cell': cell,
      'address': address,
      'status': status,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      name: map['name'],
      surname: map['surname'],
      phone: map['phone'],
      photoUrl: map['photoUrl'],
      birthDate: DateTime.parse(map['birthDate']),
      cell: map['cell'],
      address: map['address'],
      status: map['status'],
    );
  }
}
