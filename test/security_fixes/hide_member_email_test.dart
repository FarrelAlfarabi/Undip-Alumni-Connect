import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:undip_alumni_connect/data/profile_columns.dart';

/// Members cannot read each other's email (20261130120000_hide_member_email.sql).
/// The app must not ask the database for it, or every profile read fails.
void main() {
  test('profile column list has no email', () {
    final cols = kProfileColumns.split(',').map((c) => c.trim()).toList();
    expect(cols, isNot(contains('email')));
    expect(cols, containsAll(['id', 'user_id', 'name', 'city']));
  });

  test('own row gets the sign-in email', () {
    final row = withSessionEmail(
      {'id': 'p1', 'user_id': 'u1', 'name': 'Ahmad'},
      sessionUserId: 'u1',
      sessionEmail: 'a@example.com',
    );
    expect(row['email'], 'a@example.com');
  });

  test("someone else's row never gets an email", () {
    final row = withSessionEmail(
      {'id': 'p2', 'user_id': 'u2', 'name': 'Budi'},
      sessionUserId: 'u1',
      sessionEmail: 'a@example.com',
    );
    expect(row.containsKey('email'), isFalse);
  });

  test('no sign-in adds nothing', () {
    final row = withSessionEmail(
      {'id': 'p1', 'user_id': 'u1'},
      sessionUserId: null,
      sessionEmail: null,
    );
    expect(row.containsKey('email'), isFalse);
  });

  test('no app code reads or filters alumni_profiles by email', () {
    final offenders = <String>[];
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final text = f.readAsStringSync();
      if (!text.contains("from('alumni_profiles')")) continue;
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (RegExp(r"\.(eq|ilike|order|neq|inFilter)\('email'").hasMatch(lines[i])) {
          offenders.add('${f.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
