import 'package:serverpod/serverpod.dart';

import 'account_deletion_util.dart';

class AccountDeletionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Anonymizes the caller's own account and permanently revokes its
  /// login credentials -- see account_deletion_util.dart. Irreversible:
  /// there's no "undelete", only a fresh registration under a new account.
  Future<void> deleteMyAccount(Session session) async {
    final authUserId = UuidValue.fromString(
      session.authenticated!.userIdentifier,
    );
    await anonymizeAndRevokeAccount(session, authUserId);
  }
}
