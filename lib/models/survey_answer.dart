/// Representa la elección del usuario a lo largo de toda la encuesta.
/// Se va rellenando paso a paso en SurveyScreen; cuando está completa,
/// ResultScreen la usa para pedir una recomendación a TMDB.
class SurveyAnswer {
  String? contentType; // 'Película', 'Serie', 'Me da igual'
  String? style; // 'Anime', 'Realista', 'Me da igual'
  String? genre; // p.ej. 'Comedia', 'Acción'...
  String? subgenre; // depende del género elegido
  String? country; // código ISO del país, p.ej. 'ES', 'NL'
  List<String> platforms = []; // IDs de proveedor de TMDB seleccionados

  SurveyAnswer();

  @override
  String toString() =>
      'SurveyAnswer(contentType: $contentType, style: $style, genre: $genre, '
      'subgenre: $subgenre, country: $country, platforms: $platforms)';
}
