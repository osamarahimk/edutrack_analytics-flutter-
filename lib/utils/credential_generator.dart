class CredentialGenerator {
  /// Format: FirstName + First 4 letters of Last Name + School Name
  /// Example: John Doe at StMarys -> John-Doe-StMarys
  static String generateUsername({
    required String firstName, 
    required String lastName, 
    required String schoolName
  }) {
    // Clean inputs (remove spaces from school name, etc.)
    final cleanFirst = firstName.trim();
    final cleanSchool = schoolName.replaceAll(' ', '').trim();
    
    // Get first 4 letters of last name, or whole name if shorter than 4
    String cleanLast = lastName.trim();
    if (cleanLast.length > 4) {
      cleanLast = cleanLast.substring(0, 4);
    }

    return "$cleanFirst-$cleanLast-$cleanSchool";
  }

  /// Converts the username to a dummy email for Supabase
  static String toSystemEmail(String username) {
    return "$username@edutrack.internal";
  }
}