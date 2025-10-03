class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? dob;
  final String? language;
  final String? imageUrl;
  final String? planid;
  final String? isactive;
  final String? type;

  UserProfile(
      {required this.id,
      required this.name,
      required this.email,
      required this.dob,
      this.language,
      this.imageUrl,
      this.isactive,
      this.planid,
      this.type = 'user'});

  factory UserProfile.fromMap(String id, Map<String, dynamic> map) {
    print(map);
    return UserProfile(
        id: id,
        name: map['name'],
        email: map['email'],
        dob: map['dob'],
        language: map['language'],
        imageUrl: map['image'],
        isactive: map['isactive'],
        planid: map['planid'],
        type: map['type']);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'dob': dob,
      'isactive': isactive,
      'planid': planid,
      if (language != null) 'language': language,
      if (imageUrl != null) 'image': imageUrl,
      'type': type
    };
  }
}
