import '../../domain/entities/instagram_user.dart';

class InstagramUserModel extends InstagramUser {
  const InstagramUserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required super.accountType,
    super.profilePictureUrl,
  });

  factory InstagramUserModel.fromJson(Map<String, dynamic> json) {
    return InstagramUserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      fullName: json['full_name'] as String,
      profilePictureUrl: json['profile_picture_url'] as String?,
      accountType: AccountType.values.firstWhere(
        (e) => e.name == json['account_type'],
        orElse: () => AccountType.business,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'full_name': fullName,
        'profile_picture_url': profilePictureUrl,
        'account_type': accountType.name,
      };

  factory InstagramUserModel.fromEntity(InstagramUser user) {
    if (user is InstagramUserModel) return user;
    return InstagramUserModel(
      id: user.id,
      username: user.username,
      fullName: user.fullName,
      profilePictureUrl: user.profilePictureUrl,
      accountType: user.accountType,
    );
  }
}
