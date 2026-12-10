import 'package:flutter/material.dart';
import '../models/survey_answer.dart';
import '../models/movie_result.dart';
import '../services/tmdb_service.dart';

/// Asks TMDB for a recommendation using the survey answers and shows one
/// result at a time, with a button to ask for another ("already seen it").
class ResultScreen extends StatefulWidget {
  final SurveyAnswer answer;

  const ResultScreen({super.key, required this.answer});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  List<MovieResult> _results = [];
  int _index = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await TmdbService.fetchRecommendations(widget.answer);
      setState(() {
        _results = results;
        _index = 0;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not connect to TMDB:\n$e';
        _loading = false;
      });
    }
  }

  void _alreadySeen() {
    setState(() {
      if (_index < _results.length - 1) {
        _index++;
      } else {
        // Ran out of results on this page: for now we loop back to the
        // first one. Possible improvement: fetch the next page.
        _index = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your recommendation')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_results.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No results match these filters.\nTry a different genre or platform.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return _buildResult(_results[_index]);
  }

  Widget _buildResult(MovieResult movie) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (movie.posterUrl != null)
            Expanded(
              child: Image.network(
                movie.posterUrl!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Icon(Icons.image_not_supported, size: 80)),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            movie.title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            movie.overview,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _alreadySeen,
            child: const Text("I've already seen this"),
          ),
        ],
      ),
    );
  }
}
