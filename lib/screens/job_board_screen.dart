import '../widgets/job_type_chip.dart';
import '../util/job_types.dart';
import '../nav/back_guard.dart';

import '../data/stale_cache.dart';

import 'package:flutter/material.dart';

import '../widgets/press_feedback.dart';

import '../widgets/job_status_chip.dart';

import '../widgets/responsive_list.dart';
import '../util/app_language.dart';

import '../widgets/app_photo.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/block_list.dart';
import '../widgets/error_view.dart';
import '../util/friendly_error.dart';
import '../widgets/filter_dropdown.dart';
import 'job_detail_screen.dart';
import 'my_job_postings_screen.dart';
import 'post_job_screen.dart';

/// Job board list view (Day 5) + navigation to job detail (Day 6). Free
/// browsing for everyone — the contact button / visual paywall lives on
/// JobDetailScreen.
///
/// Search + filters (added later) follow the same client-side pattern as
/// the Alumni Directory (directory_screen.dart) — fine for a handful of
/// seed jobs, not meant to scale past the demo.
class JobBoardScreen extends StatefulWidget {
  const JobBoardScreen({
    super.key,
    required this.currentUser,
    this.showBack = false,
    this.embedded = false,
    this.fetchJobs,
  });

  /// Injectable for tests; default to the Supabase queries.
  final Future<List<Map<String, dynamic>>> Function()? fetchJobs;

  /// True when pushed from the Home hub (shows a back arrow).
  final bool showBack;

  /// True inside the Market tab, which already has the app bar. Then this
  /// screen is just the list and its Post a Job button.
  final bool embedded;

  /// The verified alumnus currently using the app, as a shared notifier —
  /// needed so a posted job records who posted it.
  final ValueNotifier<Map<String, dynamic>> currentUser;

  @override
  State<JobBoardScreen> createState() => _JobBoardScreenState();
}

class _JobBoardScreenState extends State<JobBoardScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  final _searchController = TextEditingController();
  String _industry = kAllFilter;
  String _company = kAllFilter;
  // Default shows only open jobs; closed ones are one tap away.
  String _status = 'Dibuka';
  String _type = kAllFilter;

  late final SearchDebounce _searchDebounce;

  @override
  void initState() {
    super.initState();
    _future = _fetchJobs();
    _searchDebounce = SearchDebounce(_searchController, () {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchDebounce.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _cacheKey = 'jobs';

  Future<List<Map<String, dynamic>>> _fetchJobs() =>
      StaleCache.remember(_cacheKey, _loadJobs());

  Future<List<Map<String, dynamic>>> _loadJobs() async {
    if (widget.fetchJobs != null) {
      final rows = await widget.fetchJobs!();
      await BlockList.shared.ensureLoaded();
      return BlockList.shared.filter(rows, (j) => j['posted_by'] as String?);
    }
    final rows = await Supabase.instance.client
        .from('job_posts')
        .select('*, poster:alumni_profiles(name)')
        .order('created_at', ascending: false);
    await BlockList.shared.ensureLoaded();
    return BlockList.shared.filter(
      List<Map<String, dynamic>>.from(rows as List),
      (j) => j['posted_by'] as String?,
    );
  }

  List<Map<String, dynamic>> _applyFilters(List<Map<String, dynamic>> all) {
    final query = _searchController.text.trim().toLowerCase();

    return all.where((j) {
      if (_industry != kAllFilter && j['industry'] != _industry) {
        return false;
      }
      if (_company != kAllFilter && j['company'] != _company) return false;
      if (_type != kAllFilter && jobTypeLabel(j['job_type']) != _type) {
        return false;
      }
      if (_status == 'Dibuka' && jobIsClosed(j)) return false;
      if (_status == 'Ditutup' && !jobIsClosed(j)) return false;
      if (query.isNotEmpty) {
        final title = (j['title'] as String? ?? '').toLowerCase();
        final company = (j['company'] as String? ?? '').toLowerCase();
        final description = (j['description'] as String? ?? '').toLowerCase();
        if (!title.contains(query) &&
            !company.contains(query) &&
            !description.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  bool get _hasActiveFilters =>
      _searchController.text.isNotEmpty ||
      _industry != kAllFilter ||
      _company != kAllFilter ||
      _type != kAllFilter ||
      _status != 'Dibuka';

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _industry = kAllFilter;
      _company = kAllFilter;
      _status = 'Dibuka';
      _type = kAllFilter;
    });
  }

  Future<void> _postJob() async {
    if (!mounted) return;
    final posted = await Navigator.of(context).push<bool>(
      AppRoute(
        builder: (_) =>
            PostJobScreen(posterId: widget.currentUser.value['id'] as String),
      ),
    );
    if (posted == true) {
      setState(() {
        _future = _fetchJobs();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(tr('Job Board')),
              automaticallyImplyLeading: widget.showBack,
              actions: [
                IconButton(
                  key: const Key('my-job-postings'),
                  tooltip: tr('My job postings'),
                  icon: const Icon(Icons.assignment_outlined),
                  onPressed: () => Navigator.of(context).push(
                    AppRoute(
                      builder: (_) =>
                          MyJobPostingsScreen(currentUser: widget.currentUser),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _postJob,
        icon: const Icon(Icons.add),
        label: Text(tr('Post a Job')),
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          initialData: StaleCache.peek<List<Map<String, dynamic>>>(_cacheKey),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorView(
                message: friendlyLoadError('the job board', snapshot.error),
                screen: 'Job board',
                error: snapshot.error,
                onRetry: () => setState(() {
                  _future = _fetchJobs();
                }),
              );
            }

            final all = snapshot.data ?? [];
            if (all.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    tr('No jobs posted yet. Be the first alumnus to post one.'),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final jobs = _applyFilters(all);
            final industries = distinctSortedValues(all, 'industry');
            final companies = distinctSortedValues(all, 'company');

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: ClearableSearchField(
                    controller: _searchController,
                    hintText: tr('Search by title, company, or description...'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilterDropdown(
                          label: tr('Industry'),
                          value: _industry,
                          options: industries,
                          onChanged: (v) => setState(() => _industry = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilterDropdown(
                          label: tr('Company'),
                          value: _company,
                          options: companies,
                          onChanged: (v) => setState(() => _company = v),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilterDropdown(
                          key: const Key('job-type-filter'),
                          label: tr('Tipe'),
                          value: _type,
                          options: [kAllFilter, ...kJobTypes.values],
                          onChanged: (v) => setState(() => _type = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilterDropdown(
                          key: const Key('job-status-filter'),
                          label: 'Status',
                          value: _status,
                          options: const ['Dibuka', 'Ditutup', 'Semua'],
                          onChanged: (v) => setState(() => _status = v),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_hasActiveFilters)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: ClearFiltersButton(
                      active: true,
                      onPressed: _clearFilters,
                    ),
                  )
                else
                  const SizedBox(height: 4),
                Expanded(
                  child: jobs.isEmpty
                      ? Center(child: Text(tr('No jobs match these filters.')))
                      : RefreshIndicator(
                          onRefresh: () async {
                            setState(() => _future = _fetchJobs());
                            try {
                              await _future;
                            } catch (_) {}
                          },
                          child: ResponsiveListView(
                            minTileWidth: 320,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            itemCount: jobs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) => _JobCard(
                              job: jobs[i],
                              onTap: () {
                                Navigator.of(context).push(
                                  AppRoute(
                                    builder: (_) => JobDetailScreen(
                                      job: jobs[i],
                                      currentUser: widget.currentUser,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final Map<String, dynamic> job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final poster = job['poster'] as Map<String, dynamic>?;
    final posterName = poster?['name'] as String? ?? 'Alumni';

    return PressFeedback(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((job['image_url'] as String?)?.isNotEmpty == true) ...[
                  AppPhoto(
                    url: job['image_url'] as String,
                    semanticLabel: job['title'] as String?,
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        job['title'] as String? ?? '',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    JobStatusChip(job: job),
                  ],
                ),
                if (jobTypeLabel(job['job_type']) != null) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: JobTypeChip(job: job),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  [
                    job['company'] as String? ?? '',
                    if ((job['industry'] as String?)?.isNotEmpty == true)
                      job['industry'] as String,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if ((job['description'] as String?)?.isNotEmpty == true) ...[
                  const SizedBox(height: 10),
                  Text(
                    job['description'] as String,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  trf('Posted by {0}', [posterName]),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
