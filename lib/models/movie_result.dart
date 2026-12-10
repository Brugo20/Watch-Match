/// Un resultado (película o serie) devuelto por TMDB, ya simplificado a
/// solo los campos que la app necesita mostrar.
class MovieResult {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;

  MovieResult({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
  });

  factory MovieResult.fromJson(Map<String, dynamic> json, {required bool isTv}) {
    return MovieResult(
      id: json['id'] as int,
      title: (isTv ? json['name'] : json['title']) as String? ?? 'Sin título',
      overview: json['overview'] as String? ?? 'Sin descripción.',
      posterPath: json['poster_path'] as String?,
    );
  }

  /// URL completa del póster, o null si TMDB no tiene imagen para este título.
  String? get posterUrl =>
      posterPath == null ? null : 'https://image.tmdb.org/t/p/w500$posterPath';
}
