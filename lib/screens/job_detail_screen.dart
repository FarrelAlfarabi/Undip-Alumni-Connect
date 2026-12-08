import '../widgets/job_type_chip.dart';
import '../nav/back_guard.dart';

import 'package:flutter/material.dart';

import '../widgets/job_status_chip.dart';

import '../util/app_language.dart';

import '../widgets/app_photo.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/report_repository.dart';
import '../util/friendly_error.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/content_actions_menu.dart';
import '../widgets/error_view.dart';
import 'apply_job_screen.dart';
import 'job_applicants_screen.dart';

/// Job detail view. Verified alumni see the full posting, the poster's
/// contact info and the Apply button, and can post jobs, all for free.
///
/// Also the entry point for the job application feature (added 17 Sep
/// 2026): other alumni can apply (see apply_job_screen.dart); the poster sees an
/// applicant count and a link to review them (job_applicants_screen.dart)
/// instead. There's no real push/email notification in this demo — the
/// count shown here *is* the "notification," visible next time the
/// poster opens the app.
///
/// [currentUser] is a shared notifier (see profile_detail_screen.dart's
/// doc comment).
class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({
    super.key,
    required this.job,
    required this.currentUser,
    this.loadApplicantCount,
    this.loadHasApplied,
    this.withdraw,
  });

  /// Injectable for tests; default to the Supabase queries.
  final Future<int> Function()? loadApplicantCount;
  final Future<bool> Function()? loadHasApplied;

  /// Takes back my application. Defaults to the database call.
  final Future<void> Function()? withdraw;

  final Map<String, dynamic> job;
  final ValueNotifier<Map<String, dynamic>> currentUser;

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  Future<int>? _applicantCountFuture;
  Future<bool>? _hasAppliedFuture;

  bool get _isOwnJob =>
      widget.job['posted_by'] == widget.currentUser.value['id'];

  @override
  void initState() {
    super.initState();
    if (_isOwnJob) {
      _applicantCountFuture = _fetchApplicantCount();
    } else {
      _hasAppliedFuture = _fetchHasApplied();
    }
  }

  Future<int> _fetchApplicantCount() async {
    if (widget.loadApplicantCount != null) return widget.loadApplicantCount!();
    final rows = await Supabase.instance.client.rpc(
      'job_applicant_counts',
      params: {'p_poster': widget.currentUser.value['id']},
    );
    for (final r in rows as List) {
      if ((r as Map)['job_post_id'] == widget.job['id']) {
        return (r['applicant_count'] as num).toInt();
      }
    }
    return 0;
  }

  // Checked so the applicant can't submit a duplicate application by
  // accident — there's no unique constraint at the database level (see
  // the job_applications migration), so this is purely a UI guard.
  Future<bool> _fetchHasApplied() async {
    if (widget.loadHasApplied != null) return widget.loadHasApplied!();
    final exists = await Supabase.instance.client.rpc(
      'job_application_exists',
      params: {
        'p_applicant': widget.currentUser.value['id'],
        'p_job': widget.job['id'],
      },
    );
    return exists == true;
  }

  Future<void> _withdraw() async {
    final ok = await confirmDelete(
      context,
      title: tr('Tarik lamaran?'),
      body: tr(
        'Lamaranmu untuk lowongan ini akan dihapus. Kamu bisa melamar '
        'lagi nanti.',
      ),
      action: 'Tarik lamaran',
    );
    if (!ok || !mounted) return;
    try {
      if (widget.withdraw != null) {
        await widget.withdraw!();
      } else {
        await Supabase.instance.client.rpc(
          'job_application_withdraw',
          params: {
            'p_applicant': widget.currentUser.value['id'],
            'p_job': widget.job['id'],
          },
        );
      }
      if (!mounted) return;
      setState(() {
        _hasAppliedFuture = Future.value(false);
      });
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(
          context,
          message: friendlyError(e),
          screen: 'Job detail',
          error: e,
        );
      }
    }
  }

  Future<void> _apply(BuildContext context) async {
    final applied = await Navigator.of(context).push<bool>(
      AppRoute(
        builder: (_) => ApplyJobScreen(
          job: widget.job,
          applicant: widget.currentUser.value,
        ),
      ),
    );
    if (applied == true) {
      setState(() {
        _hasAppliedFuture = Future.value(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final poster = widget.job['poster'] as Map<String, dynamic>?;
    final posterName = poster?['name'] as String? ?? 'Alumni';

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Job Details')),
        actions: [
          ContentActionsMenu(
            currentUserId: widget.currentUser.value['id'] as String,
            ownerId: widget.job['posted_by'] as String?,
            ownerName: posterName,
            reportType: ReportTarget.job,
            targetId: widget.job['id'] as String?,
            what: 'lowongan ini',
            onBlocked: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if ((widget.job['image_url'] as String?)?.isNotEmpty ==
                      true) ...[
                    AppPhoto(
                      url: widget.job['image_url'] as String,
                      semanticLabel: widget.job['title'] as String?,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    widget.job['title'] as String? ?? '',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      children: [
                        JobStatusChip(job: widget.job),
                        JobTypeChip(job: widget.job),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      widget.job['company'] as String? ?? '',
                      if ((widget.job['industry'] as String?)?.isNotEmpty ==
                          true)
                        widget.job['industry'] as String,
                    ].join(' · '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.job['description'] as String? ?? '',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    trf('Posted by {0}', [posterName]),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_isOwnJob) ...[
                    Row(
                      key: const Key('owner-contact'),
                      children: [
                        Icon(
                          Icons.mail_outline,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.job['contact_info'] as String? ??
                                tr('No contact info provided.'),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<int>(
                      future: _applicantCountFuture,
                      builder: (context, snapshot) {
                        final count = snapshot.data;
                        final notify = widget.job['notify_on_apply'] != false;
                        // notify_on_apply on: proactive "N applications
                        // received" banner (the demo's notification
                        // surface). Off: same "View Applicants" access,
                        // without the notification-style emphasis — the
                        // poster opted out of being told.
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: notify
                                ? theme.colorScheme.secondaryContainer
                                : theme.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.people_outline,
                                color: notify
                                    ? theme.colorScheme.onSecondaryContainer
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  !notify
                                      ? tr(
                                          'Applicant notifications are off for this job.',
                                        )
                                      : count == null
                                      ? tr('Loading applicants…')
                                      : count == 0
                                      ? tr('No applications yet.')
                                      : count == 1
                                      ? tr('1 application received.')
                                      : trf('{0} applications received.', [
                                          count,
                                        ]),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: notify
                                        ? theme.colorScheme.onSecondaryContainer
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: count == null
                                    ? null
                                    : () {
                                        Navigator.of(context).push(
                                          AppRoute(
                                            builder: (_) => JobApplicantsScreen(
                                              job: widget.job,
                                            ),
                                          ),
                                        );
                                      },
                                child: Text(tr('View Applicants')),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ] else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.mail_outline,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.job['contact_info'] as String? ??
                                      tr('No contact info provided.'),
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        FutureBuilder<bool>(
                          future: _hasAppliedFuture,
                          builder: (context, snapshot) {
                            final hasApplied = snapshot.data ?? false;
                            if (hasApplied) {
                              return Column(
                                children: [
                                  FilledButton.icon(
                                    onPressed: null,
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                    ),
                                    label: Text(tr('Applied')),
                                  ),
                                  TextButton(
                                    key: const Key('withdraw-application'),
                                    onPressed: _withdraw,
                                    child: Text(tr('Tarik lamaran')),
                                  ),
                                ],
                              );
                            }
                            if (jobIsClosed(widget.job)) {
                              return FilledButton.icon(
                                key: const Key('apply-closed'),
                                onPressed: null,
                                icon: const Icon(Icons.lock_outline),
                                label: Text(tr('Lowongan ditutup')),
                              );
                            }
                            return FilledButton.icon(
                              onPressed: () => _apply(context),
                              icon: const Icon(Icons.send_outlined),
                              label: Text(tr('Apply to this Job')),
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
