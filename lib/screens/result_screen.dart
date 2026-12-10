import 'package:flutter/material.dart';
import '../models/survey_answer.dart';
import '../models/movie_result.dart';
import '../services/tmdb_service.dart';
import 'survey_screen.dart';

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
  final Set<int> _seenIds = {};
  int _index = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await TmdbService.fetchRecommendations(widget.answer);
      setState(() {
        _results = results;
        _seenIds.addAll(results.map((m) => m.id));
        _index = 0;
        _loading = false;
      });
    } catch (e) {
      // We show a friendly message instead of the raw exception: the
      // technical one includes the full request URL, which has our TMDB
      // API key in it, so it shouldn't end up on screen.
      setState(() {
        _error = _friendlyError(e);
        _loading = false;
      });
    }
  }

  String _friendlyError(Object e) {
    final message = e.toString();
    if (message.contains('SocketException') ||
        message.contains('Failed host lookup') ||
        message.contains('Network is unreachable')) {
      return 'No internet connection.\nCheck your connection and try again.';
    }
    return 'Something went wrong getting a recommendation.\nPlease try again in a moment.';
  }

  Future<void> _alreadySeen() async {
    if (_index < _results.length - 1) {
      setState(() => _index++);
      return;
    }

    // Ran out of the results we already had: ask TMDB for more instead of
    // looping back to the first one. We exclude everything already shown
    // so we don't repeat.
    setState(() => _loadingMore = true);
    try {
      final more = await TmdbService.fetchMoreRecommendations(
        widget.answer,
        _seenIds,
      );
      setState(() {
        _loadingMore = false;
        if (more.isNotEmpty) {
          final nextIndex = _results.length;
          _results.addAll(more);
          _seenIds.addAll(more.map((m) => m.id));
          _index = nextIndex;
        } else {
          // TMDB has nothing new left for this filter: loop back as a
          // last resort.
          _index = 0;
        }
      });
    } catch (e) {
      // If the extra request fails, stay on the current result instead of
      // leaving the screen stuck loading.
      setState(() => _loadingMore = false);
    }
  }

  /// Takes the user back to a brand new survey (not just "back": it
  /// clears the whole navigation stack, so the old answers aren't kept).
  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => Builder(
          builder: (innerContext) => SurveyScreen(
            onFinished: (answer) {
              Navigator.of(innerContext).push(
                MaterialPageRoute(builder: (_) => ResultScreen(answer: answer)),
              );
            },
          ),
        ),
      ),
      (route) => false,
    );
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Try again'),
              ),
            ],
          ),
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
            onPressed: _loadingMore ? null : _alreadySeen,
            child: _loadingMore
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("I've already seen this"),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _goHome,
            icon: const Icon(Icons.home),
            label: const Text('Back to start'),
          ),
        ],
      ),
    );
  }
}
