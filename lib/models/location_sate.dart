class LocationState {
  final String id;
  final String name;
  final String code;
  final String groupId;

  LocationState({
    required this.id,
    required this.name,
    required this.code,
    required this.groupId,
  });

  factory LocationState.fromJson(Map<String, dynamic> json) {
    return LocationState(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      groupId: json['groupid'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'groupid': groupId,
    };
  }
}
