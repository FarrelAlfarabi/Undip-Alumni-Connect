/// Every alumni_profiles column the app may read. The API roles get select
/// column by column, so a new column needs a grant in the database and a
/// line here.
///
/// No email: members cannot read each other's email
/// (20261130120000_hide_member_email.sql). Your own email comes from your
/// sign-in, see [withSessionEmail].
const String kProfileColumns =
    'id, user_id, name, faculty, major, graduation_year, '
    'current_employer, current_role, industry, company, city, '
    'verification_status, created_at, updated_at, '
    'policy_version, policy_accepted_at, deleted_at, bio, linkedin_url';

/// Adds the signed-in person's email to their own profile row. Someone
/// else's row is returned unchanged, so it never carries an email.
Map<String, dynamic> withSessionEmail(
  Map<String, dynamic> row, {
  required String? sessionUserId,
  required String? sessionEmail,
}) {
  if (sessionUserId == null ||
      sessionEmail == null ||
      row['user_id'] != sessionUserId) {
    return row;
  }
  return {...row, 'email': sessionEmail};
}
