class AppConstants {
  static const String privacyPolicyUrl = 'https://example.com/privacy';

  static const List<String> matchTypes = ['F5', 'F7', 'F8', 'F11'];

  static String matchTypeLabel(String type) {
    switch (type) {
      case 'F5':
        return 'Fútbol 5';
      case 'F7':
        return 'Fútbol 7';
      case 'F8':
        return 'Fútbol 8';
      case 'F11':
        return 'Fútbol 11';
      default:
        return type;
    }
  }
}
