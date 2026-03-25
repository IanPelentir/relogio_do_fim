class UserModel {
  final String uid;
  final String email;
  final List<String> favoriteEventIds;

  UserModel({
    required this.uid,
    required this.email,
    required this.favoriteEventIds,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      email: map['email'] ?? '',
      favoriteEventIds: List<String>.from(map['favoriteEventIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'favoriteEventIds': favoriteEventIds,
    };
  }
}
