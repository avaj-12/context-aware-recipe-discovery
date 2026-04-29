class CuisineMap {
  static const Map<String, String> _map = {
    'IN': 'Indian',
    'IT': 'Italian',
    'JP': 'Japanese',
    'CN': 'Chinese',
    'FR': 'French',
    'MX': 'Mexican',
    'US': 'American',
    'GB': 'British',
    'TH': 'Thai',
    'GR': 'Greek',
    'CA': 'Canadian',
    'ES': 'Spanish',
    'TR': 'Turkish',
    'VN': 'Vietnamese',
    'MA': 'Moroccan',
    'NL': 'Dutch',
    'EG': 'Egyptian',
    'HR': 'Croatian',
    'RU': 'Russian',
    'PH': 'Filipino',
  };

  static String fromCountryCode(String code) {
    return _map[code.toUpperCase()] ?? 'Italian';
  }
}
