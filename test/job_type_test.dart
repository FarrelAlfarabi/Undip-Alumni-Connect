import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:undip_alumni_connect/screens/job_board_screen.dart';
import 'package:undip_alumni_connect/screens/job_detail_screen.dart';
import 'package:undip_alumni_connect/screens/my_job_postings_screen.dart';
import 'package:undip_alumni_connect/util/job_types.dart';

void main() {
  test('job types include Magang and map keys to labels', () {
    expect(kJobTypeKeys, contains('internship'));
    expect(jobTypeLabel('internship'), 'Magang');
    expect(jobTypeLabel('full_time'), 'Penuh waktu');
    expect(jobTypeLabel(null), isNull);
    expect(jobTypeLabel('unknown'), isNull);
  });

  final intern = {
    'id': 'a',
    'title': 'Intern Role',
    'company': 'A',
    'description': 'x',
    'job_type': 'internship',
  };
  final full = {
    'id': 'b',
    'title': 'Staff Role',
    'company': 'B',
    'description': 'y',
    'job_type': 'full_time',
  };

  testWidgets('board shows the type and filters by it', (t) async {
    t.view.physicalSize = const Size(600, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: JobBoardScreen(
          currentUser: ValueNotifier({'id': 'me'}),
          fetchJobs: () async => [intern, full],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Intern Role'), findsOneWidget);
    expect(find.text('Staff Role'), findsOneWidget);
    expect(find.byKey(const Key('job-type-chip')), findsNWidgets(2));
    expect(find.text('Magang'), findsOneWidget);
    await t.tap(find.byKey(const Key('job-type-filter')));
    await t.pumpAndSettle();
    await t.tap(find.text('Magang').last);
    await t.pumpAndSettle();
    expect(find.text('Intern Role'), findsOneWidget);
    expect(find.text('Staff Role'), findsNothing);
  });

  testWidgets('detail shows the type', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: JobDetailScreen(
          job: intern,
          currentUser: ValueNotifier({'id': 'me'}),
          loadApplicantCount: () async => 0,
          loadHasApplied: () async => false,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('job-type-chip')), findsOneWidget);
    expect(find.text('Magang'), findsOneWidget);
  });

  testWidgets('poster can change the type when editing', (t) async {
    t.view.physicalSize = const Size(600, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final calls = <(String, Map<String, dynamic>)>[];
    await t.pumpWidget(
      MaterialApp(
        home: MyJobPostingsScreen(
          currentUser: ValueNotifier({'id': 'me'}),
          fetch: (id) async => [
            {
              'id': 'j1',
              'title': 'Analyst',
              'company': 'Bank X',
              'description': 'Kerja',
              'job_type': 'full_time',
            },
          ],
          rpc: (f, p) async => calls.add((f, p)),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('edit-job-j1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('edit-job-type')));
    await t.pumpAndSettle();
    await t.tap(find.text('Magang').last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('edit-save')));
    await t.pumpAndSettle();
    expect(calls.single.$2['p_job_type'], 'internship');
  });
}
