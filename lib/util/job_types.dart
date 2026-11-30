/// Job types a poster can pick. The key is stored in job_posts.job_type
/// (checked by the database); the label is what members see.
const Map<String, String> kJobTypes = {
  'full_time': 'Penuh waktu',
  'part_time': 'Paruh waktu',
  'contract': 'Kontrak',
  'internship': 'Magang',
};

List<String> get kJobTypeKeys => kJobTypes.keys.toList();

/// Label for a stored key, or null when empty or unknown.
String? jobTypeLabel(Object? key) => kJobTypes[key];
