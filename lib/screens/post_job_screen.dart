import '../util/job_types.dart';
import 'package:flutter/material.dart';

import '../util/app_language.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/marketplace_image_picker.dart';
import 'photo_adjust_screen.dart';
import '../data/marketplace_repository.dart' show imageContentType;
import '../util/friendly_error.dart';
import '../widgets/error_view.dart';
import '../widgets/image_size_hint.dart';
import '../data/profile_fields.dart';

/// Stores the job photo and returns its public link. Replaced in tests.
typedef JobPhotoUploader = Future<String> Function(
  String posterId,
  PickedImage image,
);

Future<String> _uploadJobPhoto(String posterId, PickedImage image) async {
  final bucket = Supabase.instance.client.storage.from('job-photos');
  final safe = image.name.replaceAll(RegExp(r'[^\w.\-]'), '_');
  final path = '$posterId/${DateTime.now().millisecondsSinceEpoch}_$safe';
  await bucket.uploadBinary(
    path,
    image.bytes,
    fileOptions: FileOptions(contentType: imageContentType(image.name)),
  );
  return bucket.getPublicUrl(path);
}

/// A small curated set of common titles for the roles Ikafe/FEB alumni
/// actually post (business, finance, and adjacent tech roles — matches
/// this app's faculty-wide scope per PROJECT_NOTES.md, not a generic
/// jobs-site list). Merged with titles already used in real job_posts
/// rows so the suggestions improve as the board fills up.
const List<String> _commonJobTitles = [
  'Accountant',
  'Auditor',
  'Business Analyst',
  'Business Development Manager',
  'Data Analyst',
  'Digital Marketing Specialist',
  'Finance Manager',
  'Financial Analyst',
  'HR Generalist',
  'Investment Analyst',
  'Marketing Manager',
  'Operations Manager',
  'Product Manager',
  'Project Manager',
  'Relationship Manager',
  'Risk Analyst',
  'Sales Executive',
  'Software Engineer',
  'Supply Chain Analyst',
  'Tax Consultant',
];

/// Post-a-job form (Day 5). No visual paywall here — anyone verified can
/// post. Contact-button gating is Day 6's job, on the (not yet built) job
/// detail view.
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({
    super.key,
    required this.posterId,
    this.pickPhoto = pickListingImage,
    this.uploadPhoto = _uploadJobPhoto,
  });

  final String posterId;
  final ImagePickerFn pickPhoto;
  final JobPhotoUploader uploadPhoto;

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _industryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();
  String? _jobType;
  final _titleFocus = FocusNode();
  bool _notifyOnApply = true;
  bool _requireCv = false;
  bool _requireLinkedin = false;
  bool _requirePortfolio = false;
  bool _requireCoverNote = false;

  PickedImage? _picked;
  String? _photoError;
  bool _saving = false;
  String? _error;
  Object? _lastError;

  List<String> _titleOptions = _commonJobTitles;

  @override
  void initState() {
    super.initState();
    _loadTitleOptions();
  }

  // Best-effort: if this fails (offline, RLS, whatever), the curated
  // static list above is still there as a fallback — autocomplete is a
  // convenience, not something the form depends on to work.
  Future<void> _loadTitleOptions() async {
    try {
      final rows = await Supabase.instance.client
          .from('job_posts')
          .select('title');
      final existingTitles = List<Map<String, dynamic>>.from(rows as List)
          .map((r) => r['title'] as String?)
          .whereType<String>()
          .where((t) => t.trim().isNotEmpty);

      final merged = <String>{..._commonJobTitles, ...existingTitles}.toList()
        ..sort();
      if (mounted) setState(() => _titleOptions = merged);
    } catch (_) {
      // Keep the static fallback list — see comment above.
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _industryController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    try {
      final raw = await widget.pickPhoto();
      if (raw == null || !mounted) return;
      final picked = await PhotoAdjust.run(context, raw);
      if (picked == null || !mounted) return;
      setState(() {
        _picked = picked;
        _photoError = null;
      });
    } on ImagePickException catch (e) {
      if (!mounted) return;
      setState(() => _photoError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _photoError = 'Could not open that image. Try another.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final photo = _picked;
      final imageUrl = photo == null
          ? null
          : await widget.uploadPhoto(widget.posterId, photo);
      await Supabase.instance.client.from('job_posts').insert({
        'image_url': ?imageUrl,
        'posted_by': widget.posterId,
        'title': _titleController.text.trim(),
        'company': _companyController.text.trim(),
        'industry': _industryController.text.trim(),
        'job_type': _jobType,
        'description': _descriptionController.text.trim(),
        'contact_info': _contactController.text.trim(),
        'notify_on_apply': _notifyOnApply,
        'require_cv': _requireCv,
        'require_linkedin': _requireLinkedin,
        'require_portfolio': _requirePortfolio,
        'require_cover_note': _requireCoverNote,
      });

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = friendlyError(e);
        _lastError = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Post a Job'))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Autocomplete<String>(
                      textEditingController: _titleController,
                      focusNode: _titleFocus,
                      optionsBuilder: (textEditingValue) {
                        final query = textEditingValue.text
                            .trim()
                            .toLowerCase();
                        if (query.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return _titleOptions.where(
                          (title) => title.toLowerCase().contains(query),
                        );
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onFieldSubmitted) {
                            return TextFormField(
                              controller: controller,
                              inputFormatters: const [CodePointLimit(200)],
                              focusNode: focusNode,
                              enabled: !_saving,
                              decoration: InputDecoration(
                                labelText: tr('Job Title'),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? tr('Required')
                                  : null,
                            );
                          },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _companyController,
                      inputFormatters: const [CodePointLimit(200)],
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: tr('Company'),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? tr('Required')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String?>(
                      key: const Key('post-job-type'),
                      initialValue: _jobType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr('Job type'),
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final e in kJobTypes.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _jobType = v),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _industryController,
                      inputFormatters: const [CodePointLimit(100)],
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: tr('Industry'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      inputFormatters: const [CodePointLimit(10000)],
                      enabled: !_saving,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: tr('Description'),
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? tr('Required')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contactController,
                      inputFormatters: const [CodePointLimit(500)],
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: tr('Contact Info (email, phone, etc.)'),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? tr('Required')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr('Photo (optional)'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    if (_picked != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 3 / 2,
                            child: Image.memory(
                              _picked!.bytes,
                              key: const Key('job-photo-preview'),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          key: const Key('job-photo-pick'),
                          onPressed: _saving ? null : _choosePhoto,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(
                            tr(
                              _picked == null ? 'Choose photo' : 'Change photo',
                            ),
                          ),
                        ),
                        if (_picked != null)
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => setState(() => _picked = null),
                            child: Text(tr('Remove')),
                          ),
                      ],
                    ),
                    const ImageSizeHint(),
                    if (_photoError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _photoError!,
                          key: const Key('job-photo-error'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _notifyOnApply,
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _notifyOnApply = v),
                      title: Text(tr('Notify me when someone applies')),
                      subtitle: Text(
                        tr(
                          'Demo scope: shown as an applicant count on this '
                          'job, not a real push/email notification.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr('Require applicants to provide'),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _requireCv,
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _requireCv = v ?? false),
                      title: const Text('CV'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _requireLinkedin,
                      onChanged: _saving
                          ? null
                          : (v) =>
                                setState(() => _requireLinkedin = v ?? false),
                      title: Text(tr('LinkedIn URL')),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _requirePortfolio,
                      onChanged: _saving
                          ? null
                          : (v) =>
                                setState(() => _requirePortfolio = v ?? false),
                      title: Text(tr('Portfolio / other link')),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _requireCoverNote,
                      onChanged: _saving
                          ? null
                          : (v) =>
                                setState(() => _requireCoverNote = v ?? false),
                      title: Text(tr('Cover note')),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      InlineError(
                        message: trf('Post failed. {0}', [_error]),
                        screen: 'Post a job',
                        error: _lastError,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(tr('Post Job')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
