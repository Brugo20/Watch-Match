# WatchMatch

App para decidir qué ver (película o serie) cuando no sabes qué elegir. Responde unas pocas preguntas y te da UNA recomendación real, disponible en tu país y en las plataformas de streaming que tengas.

Proyecto escolar para el keuzedeel **Mobile application development (K0497)**.

## Funcionalidades

- Encuesta en cascada: película / serie / da igual → Realistic / Animated / Anime → género → subgénero
- Conexión a la [API de TMDB](https://www.themoviedb.org/), filtrada por tu país y tus plataformas de streaming
- Resultados en un orden distinto cada vez, aunque repitas las mismas respuestas
- Botón **"I've already seen this"**: pide otra recomendación nueva a TMDB sin repetir las que ya has visto
- Botón **"Back to start"**: vuelve a una encuesta limpia
- Pantallas de error claras (sin conexión, sin resultados) en vez de dejarte con una pantalla en blanco

## Tecnologías

- [Flutter](https://flutter.dev/) / Dart
- [TMDB API](https://developer.themoviedb.org/docs) (`discover/movie` y `discover/tv`)
- Paquete [`http`](https://pub.dev/packages/http) para las peticiones a la API

## Cómo ejecutarlo

1. Clona este repositorio y entra en la carpeta del proyecto.
2. Instala las dependencias:

   ```
   flutter pub get
   ```

3. Consigue tu propia API key en [developer.themoviedb.org](https://developer.themoviedb.org/) (gratis) y ponla en `lib/services/tmdb_service.dart`, en la constante `tmdbApiKey`.
4. Conecta un móvil Android (o un emulador) y ejecuta:

   ```
   flutter run
   ```

## Estructura del proyecto

```
lib/
  models/      # SurveyAnswer, MovieResult, datos de géneros/países/plataformas
  screens/     # SurveyScreen (la encuesta) y ResultScreen (el resultado)
  services/    # TmdbService: toda la lógica de conexión con la API de TMDB
  main.dart    # arranque de la app y tema visual (colores/icono)
```

Está dividido en estas 3 capas a propósito: si en el futuro se cambia de API de datos, solo hay que tocar `services/`, no el resto de la app.

## Notas

- La API key de TMDB está puesta directamente en el código (`tmdb_service.dart`). Para un proyecto escolar está bien así; en un proyecto real no se sube una key a un repositorio público.
- Este MVP no guarda nada en ninguna base de datos: cada vez que abres la app, se hace una consulta nueva a TMDB. Guardar datos (por ejemplo para salas compartidas con amigos o un historial) queda como posible mejora futura.
- Los subgéneros de la encuesta (ej. "comedia romántica") son solo para guiar la conversación; TMDB no tiene esa categoría, así que no se usan para filtrar los resultados.

## Documentación del proyecto

El plan completo (objetivos, arquitectura, logboek, plan de pruebas y testrapport) está en un documento aparte, no en este repositorio.
