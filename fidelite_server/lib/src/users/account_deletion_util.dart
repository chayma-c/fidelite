import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart';

import '../generated/protocol.dart';

/// Scrubs PII from [AppUserRecord] and fully revokes login access for
/// [authUserId].
///
/// The record itself is never deleted -- OrderRecord and WalletTokenRecord
/// both reference it with `onDelete=Restrict`, deliberately, to protect
/// order/ticket history -- so this anonymizes it in place instead. The
/// actual credentials (password hash, sessions, refresh tokens) live on
/// the separate AuthUser row; [AuthUsers.delete] removes that row and
/// cascades to all of them via `onDelete=Cascade`, which is what actually
/// makes the account unable to log in again.
Future<void> anonymizeAndRevokeAccount(
  Session session,
  UuidValue authUserId,
) async {
  final user = await AppUserRecord.db.findById(session, authUserId);
  if (user != null) {
    await AppUserRecord.db.updateRow(
      session,
      user.copyWith(
        email: null,
        username: 'deleted-user-${authUserId.toString().substring(0, 8)}',
        fullName: null,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  await const AuthUsers().delete(session, authUserId: authUserId);
  await session.messages.authenticationRevoked(
    authUserId.uuid,
    RevokedAuthenticationUser(),
  );
}
