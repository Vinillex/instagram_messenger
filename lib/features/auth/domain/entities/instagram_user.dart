import 'package:equatable/equatable.dart';

/// The signed-in Instagram account. This app only ever holds data for the
/// currently authenticated user — there is deliberately no entity or API
/// surface for looking up other accounts.
class InstagramUser extends Equatable {
  final String id;
  final String username;
  final String fullName;
  final String? profilePictureUrl;
  final AccountType accountType;

  const InstagramUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.accountType,
    this.profilePictureUrl,
  });

  @override
  List<Object?> get props =>
      [id, username, fullName, profilePictureUrl, accountType];
}

enum AccountType { business, creator }
