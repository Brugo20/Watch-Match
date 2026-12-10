import 'package:flutter/material.dart';
import '../models/survey_answer.dart';
import '../models/catalog_data.dart';

/// The full cascading survey screen:
/// content type -> style -> genre -> subgenre -> country -> platforms.
/// When finished, it hands a complete SurveyAnswer to [onFinished].
class SurveyScreen extends StatefulWidget {
  final void Function(SurveyAnswer answer) onFinished;

  const SurveyScreen({super.key, required this.onFinished});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

enum _Step { contentType, style, genre, subgenre, country, platforms }

class _SurveyScreenState extends State<SurveyScreen> {
  _Step _step = _Step.contentType;
  final SurveyAnswer _answer = SurveyAnswer();

  void _selectContentType(String value) {
    setState(() {
      _answer.contentType = value;
      _step = _Step.style;
    });
  }

  void _selectStyle(String value) {
    setState(() {
      _answer.style = value;
      _step = _Step.genre;
    });
  }

  void _selectGenre(String value) {
    setState(() {
      _answer.genre = value;
      _step = _Step.subgenre;
    });
  }

  void _selectSubgenre(String value) {
    setState(() {
      _answer.subgenre = value;
      _step = _Step.country;
    });
  }

  void _selectCountry(String countryName) {
    setState(() {
      _answer.country = countryCodes[countryName];
      _step = _Step.platforms;
    });
  }

  void _finishPlatforms(List<String> platformNames) {
    _answer.platforms = platformNames
        .map((name) => resolveProviderId(name, _answer.country))
        .toList();
    widget.onFinished(_answer);
  }

  void _goBack() {
    setState(() {
      switch (_step) {
        case _Step.style:
          _answer.contentType = null;
          _step = _Step.contentType;
          break;
        case _Step.genre:
          _answer.style = null;
          _step = _Step.style;
          break;
        case _Step.subgenre:
          _answer.genre = null;
          _step = _Step.genre;
          break;
        case _Step.country:
          _answer.subgenre = null;
          _step = _Step.subgenre;
          break;
        case _Step.platforms:
          _answer.country = null;
          _step = _Step.country;
          break;
        case _Step.contentType:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('What are we watching today?'),
        leading: _step == _Step.contentType
            ? null
            : IconButton(icon: const Icon(Icons.arrow_back), onPressed: _goBack),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _buildStep(),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case _Step.contentType:
        return _OptionQuestion(
          question: 'What do you feel like watching today?',
          options: const ['Movie', 'TV Show', 'Either way'],
          onSelected: _selectContentType,
        );
      case _Step.style:
        return _OptionQuestion(
          question: 'Realistic, animated, or anime?',
          options: const ['Realistic', 'Animated', 'Anime', 'Either way'],
          onSelected: _selectStyle,
        );
      case _Step.genre:
        return _OptionQuestion(
          question: 'Which genre are you in the mood for?',
          options: genreList,
          onSelected: _selectGenre,
        );
      case _Step.subgenre:
        final subgenres = genreSubgenres[_answer.genre] ?? const [];
        return _OptionQuestion(
          question: 'Within ${_answer.genre}, anything more specific?',
          options: [...subgenres, 'Any subgenre'],
          onSelected: _selectSubgenre,
        );
      case _Step.country:
        return _OptionQuestion(
          question: 'Which country will you be watching from?',
          options: countryCodes.keys.toList(),
          onSelected: _selectCountry,
        );
      case _Step.platforms:
        return _MultiOptionQuestion(
          question: 'Which platforms do you have? (choose one or more)',
          options: platformProviderIds.keys.toList(),
          onFinished: _finishPlatforms,
        );
    }
  }
}

/// A single-choice question: tapping an option advances the survey.
class _OptionQuestion extends StatelessWidget {
  final String question;
  final List<String> options;
  final void Function(String value) onSelected;

  const _OptionQuestion({
    required this.question,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.separated(
            itemCount: options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final option = options[index];
              return ElevatedButton(
                onPressed: () => onSelected(option),
                child: Text(option),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A multiple-choice question (checkboxes) with a "Continue" button at the
/// end, since here the user can select more than one option.
class _MultiOptionQuestion extends StatefulWidget {
  final String question;
  final List<String> options;
  final void Function(List<String> selected) onFinished;

  const _MultiOptionQuestion({
    required this.question,
    required this.options,
    required this.onFinished,
  });

  @override
  State<_MultiOptionQuestion> createState() => _MultiOptionQuestionState();
}

class _MultiOptionQuestionState extends State<_MultiOptionQuestion> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.question, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            children: widget.options.map((option) {
              return CheckboxListTile(
                title: Text(option),
                value: _selected.contains(option),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selected.add(option);
                    } else {
                      _selected.remove(option);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _selected.isEmpty ? null : () => widget.onFinished(_selected.toList()),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
