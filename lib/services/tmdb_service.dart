import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/survey_answer.dart';
import '../models/movie_result.dart';
import '../models/catalog_data.dart';

/// Pon aquí tu API key de TMDB (developer.themoviedb.org -> tu cuenta ->
/// API -> "API Key (v3 auth)"). Para un proyecto escolar está bien dejarla
/// así, en texto; en un proyecto real no se sube una key a un repositorio
/// público.
const String tmdbApiKey = '4b43a734e6caae24e11cac297490335b';

/// ID de género "Animation" en TMDB (igual para películas y series).
const int _animationGenreId = 16;

class TmdbService {
  static const _baseUrl = 'https://api.themoviedb.org/3';
  static final _random = Random();

  /// Pide una lista de recomendaciones a TMDB según las respuestas de la
  /// encuesta (tipo, estilo, género, país, plataformas). Lanza una
  /// excepción si la petición falla; devuelve una lista vacía si TMDB no
  /// encuentra nada con esos filtros.
  static Future<List<MovieResult>> fetchRecommendations(
    SurveyAnswer answer,
  ) {
    return _fetchFiltered(answer, excludeIds: const {});
  }

  /// Pide más recomendaciones para el botón "ya vista" cuando ya no quedan
  /// más en la lista actual: se piden a propósito excluyendo las que el
  /// usuario ya ha visto en esta sesión ([excludeIds]), para no repetir.
  /// Puede devolver una lista vacía si TMDB no tiene nada más nuevo con
  /// este filtro (se gestiona en la pantalla de resultado).
  static Future<List<MovieResult>> fetchMoreRecommendations(
    SurveyAnswer answer,
    Set<int> excludeIds,
  ) {
    return _fetchFiltered(answer, excludeIds: excludeIds);
  }

  /// Para que las mismas respuestas no den siempre la misma lista en el
  /// mismo orden, se pide una página al azar (entre las que de verdad
  /// existen para ese filtro) y además se baraja el resultado.
  ///
  /// El "estilo" (answer.style) tiene 3 valores posibles aparte de "da
  /// igual": Realistic (nada de animación), Animated (animación que no
  /// sea anime: Pixar, cartoons occidentales...) y Anime (animación de
  /// origen japonés). Se filtra por género de TMDB (16 = Animation) y por
  /// idioma original, y además se repasa el resultado a mano porque TMDB
  /// no siempre etiqueta bien el idioma original de cada ficha.
  static Future<List<MovieResult>> _fetchFiltered(
    SurveyAnswer answer, {
    required Set<int> excludeIds,
  }) async {
    final isTv = answer.contentType == 'TV Show';
    final endpoint = isTv ? 'discover/tv' : 'discover/movie';
    final genreMap = isTv ? tvGenreIds : movieGenreIds;
    final genreId = genreMap[answer.genre];

    final genreIds = <int>[if (genreId != null) genreId];

    final baseParams = <String, String>{
      'api_key': tmdbApiKey,
      'language': 'en-US',
      'sort_by': 'popularity.desc',
      'include_adult': 'false',
      if (answer.country != null) 'watch_region': answer.country!,
      if (answer.platforms.isNotEmpty)
        'with_watch_providers': answer.platforms.join('|'),
    };

    switch (answer.style) {
      case 'Realistic':
        baseParams['without_genres'] = '$_animationGenreId';
        break;
      case 'Animated':
      case 'Anime':
        genreIds.add(_animationGenreId);
        break;
    }

    if (genreIds.isNotEmpty) {
      baseParams['with_genres'] = genreIds.join(',');
    }

    if (answer.style == 'Anime') {
      baseParams['with_original_language'] = 'ja';
    }

    // Primera llamada: página 1, para saber además cuántas páginas hay en
    // total con este filtro.
    var data = await _fetchPage(endpoint, baseParams, 1);
    final totalPages = (data['total_pages'] as int?) ?? 1;

    if (totalPages > 1) {
      // Nos quedamos solo entre las primeras páginas (las más populares),
      // para no acabar con resultados muy raros o poco conocidos.
      final maxPage = totalPages < 10 ? totalPages : 10;
      final randomPage = _random.nextInt(maxPage) + 1;
      if (randomPage != 1) {
        data = await _fetchPage(endpoint, baseParams, randomPage);
      }
    }

    var rawResults = (data['results'] as List<dynamic>?) ?? [];

    // Repaso extra en el cliente: TMDB no siempre clasifica bien el
    // idioma original, así que para "Animated" quitamos lo que sea
    // claramente japonés/coreano/chino (eso es terreno de "Anime"), y
    // para "Anime" nos quedamos solo con lo japonés.
    if (answer.style == 'Animated') {
      rawResults = rawResults.where((item) {
        final lang = (item as Map<String, dynamic>)['original_language'];
        return lang != 'ja' && lang != 'ko' && lang != 'zh';
      }).toList();
    } else if (answer.style == 'Anime') {
      rawResults = rawResults.where((item) {
        final lang = (item as Map<String, dynamic>)['original_language'];
        return lang == 'ja';
      }).toList();
    }

    if (excludeIds.isNotEmpty) {
      rawResults = rawResults
          .where((item) => !excludeIds.contains((item as Map<String, dynamic>)['id']))
          .toList();
    }

    final movies = rawResults
        .map(
          (item) =>
              MovieResult.fromJson(item as Map<String, dynamic>, isTv: isTv),
        )
        .toList();

    movies.shuffle(_random);
    return movies;
  }

  static Future<Map<String, dynamic>> _fetchPage(
    String endpoint,
    Map<String, String> baseParams,
    int page,
  ) async {
    final params = {...baseParams, 'page': '$page'};
    final uri =
        Uri.parse('$_baseUrl/$endpoint').replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'TMDB respondió con error ${response.statusCode}: ${response.body}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
