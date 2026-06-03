class GeminiModels {
  static const String flash = 'gemini-3-flash-preview';
  static const String pro = 'gemini-3-pro-preview';

  static const List<String> all = [flash, pro];

  static String sanitize(String? value) {
    if (value == pro) {
      return pro;
    }
    return flash;
  }
}
