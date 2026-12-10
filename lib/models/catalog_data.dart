/// "Catalog" data used by the survey and the TMDB calls.
///
/// Genres -> TMDB genre ID.
/// Note: movies and TV shows don't share exactly the same genre IDs in
/// TMDB; where there's no exact match, the closest one is used
/// (approximation, good enough for the MVP).
const Map<String, int> movieGenreIds = {
  'Comedy': 35,
  'Action': 28,
  'Drama': 18,
  'Horror': 27,
  'Science Fiction': 878,
  'Mystery': 9648,
  'Fantasy': 14,
};

const Map<String, int> tvGenreIds = {
  'Comedy': 35,
  'Action': 10759, // "Action & Adventure" on TV
  'Drama': 18,
  'Horror': 9648, // TV has no dedicated Horror genre; approximated with Mystery
  'Science Fiction': 10765, // "Sci-Fi & Fantasy" on TV
  'Mystery': 9648,
  'Fantasy': 10765,
};

/// "Home-made" subgenres to guide the conversation with the user (these
/// don't exist as such in TMDB, they're only for the survey question).
const Map<String, List<String>> genreSubgenres = {
  'Comedy': ['Romantic comedy', 'Dark comedy', 'Parody', 'Comedy-drama'],
  'Action': ['Superhero', 'Martial arts', 'War', 'Spy'],
  'Drama': ['Social drama', 'Courtroom drama', 'Biopic', 'Family drama'],
  'Horror': ['Slasher', 'Psychological horror', 'Supernatural', 'Found footage'],
  'Science Fiction': ['Dystopia', 'Time travel', 'Space', 'Cyberpunk'],
  'Mystery': ['Detective', 'Psychological thriller', 'Investigation', 'Noir'],
  'Fantasy': ['Epic', 'Dark fairy tale', 'Mythological', 'Urban'],
};

const List<String> genreList = [
  'Comedy',
  'Action',
  'Drama',
  'Horror',
  'Science Fiction',
  'Mystery',
  'Fantasy',
];

/// Most common streaming platforms and their TMDB provider ID.
/// If you need more, check (with your API key):
/// https://api.themoviedb.org/3/watch/providers/movie?api_key=YOUR_KEY&watch_region=US
const Map<String, String> platformProviderIds = {
  'Netflix': '8',
  'Amazon Prime Video': '9', // Solo válido tal cual para EE. UU.: ver resolveProviderId.
  'Disney+': '337',
  'Max (HBO)': '1899',
  'Apple TV+': '350',
};

/// TMDB usa un ID de proveedor distinto para "Amazon Prime Video" según el
/// país: el ID 9 solo tiene catálogo cargado para EE. UU.; para el resto
/// de países que soporta esta app (y en general fuera de EE. UU.), el
/// catálogo real de Amazon Prime Video está bajo el ID 119. Si se usa el
/// ID equivocado, TMDB no da ningún error: simplemente devuelve 0
/// resultados, como si no hubiera nada disponible.
///
/// Esta función devuelve el ID correcto según el país elegido en la
/// encuesta.
String resolveProviderId(String platformName, String? countryCode) {
  if (platformName == 'Amazon Prime Video' && countryCode != 'US') {
    return '119';
  }
  return platformProviderIds[platformName]!;
}

/// Available countries (ISO 3166-1 code that TMDB uses as watch_region).
const Map<String, String> countryCodes = {
  'Spain': 'ES',
  'Netherlands': 'NL',
  'Mexico': 'MX',
  'Argentina': 'AR',
  'Colombia': 'CO',
  'United States': 'US',
};
