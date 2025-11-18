/// A simple class for detecting English or Arabic based on character ranges.
class LanguageDetector {
  /// Detects the language of a given text.
  /// Returns 'ar' for Arabic, 'en' for English, or 'und' (undefined) if neither is strongly detected.
  String detect(String text) {
    if (text.isEmpty) {
      return 'und'; // Undefined for empty text
    }

    // Check for common Arabic Unicode range (Arabic script)
    // Basic Arabic (U+0600–U+06FF)
    // Arabic Supplement (U+0750–U+077F)
    // Arabic Extended-A (U+08A0–U+08FF)
    // Arabic Presentation Forms-A (U+FB50–U+FDFF)
    // Arabic Presentation Forms-B (U+FE70–U+FEFF)
    final arabicRegex = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    );

    final englishAlphabeticRegex = RegExp(r'[a-zA-Z]');

    int arabicCharCount = 0;
    int englishCharCount = 0;

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (arabicRegex.hasMatch(char)) {
        arabicCharCount++;
      } else if (englishAlphabeticRegex.hasMatch(char)) {
        englishCharCount++;
      }
    }

    // Simple heuristic: if more Arabic characters, it's Arabic. If more English, it's English.
    // Otherwise, it's undefined or mixed.
    if (arabicCharCount > englishCharCount && arabicCharCount > 0) {
      return 'ar';
    } else if (englishCharCount > arabicCharCount && englishCharCount > 0) {
      return 'en';
    } else if (arabicCharCount > 0) {
      // If only Arabic chars detected, it's Arabic
      return 'ar';
    } else if (englishCharCount > 0) {
      // If only English chars detected, it's English
      return 'en';
    }

    return 'und'; // Could not confidently detect
  }
}
