import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const QuizApp()); // avvio dell'app Flutter
}

// widget principale immutabile dell'app
class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Game', // titolo dell'app
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFDFFFE0), // colore sfondo generale
      ),
      initialRoute: '/', // rotta iniziale
      routes: {
        '/': (context) => const MainTabs(title: 'Quiz Game'), // schermata principale con tabs
        '/quiz': (context) => const QuizScreen(), // schermata quiz
        '/result': (context) => const ResultScreen(), // schermata risultato
      },
      debugShowCheckedModeBanner: false, // rimuove il banner debug
    );
  }
}

// modello per una singola domanda
class Question {
  final String text; // testo della domanda
  final List<String> options; // opzioni disponibili
  final String correct; // risposta corretta

  Question({required this.text, required this.options, required this.correct});
}

// utility per fetch di dati da rete
class NetworkUtil {
  static Future<dynamic> getJson(Uri url) async {
    final httpClient = HttpClient();
    try {
      final request = await httpClient.getUrl(url).timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json'); // setta header JSON
      final response = await request.close().timeout(const Duration(seconds: 15));
      final body = await response.transform(utf8.decoder).join(); // decodifica body
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(body); // ritorna JSON decodificato
      } else {
        throw HttpException('Status ${response.statusCode} - $body'); // errore HTTP
      }
    } finally {
      httpClient.close(force: true); // chiude client
    }
  }
}

// utility per decodifica entità HTML
String htmlUnescape(String input) {
  if (input.isEmpty) return input;
  var out = input.replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
  // converte codici decimali
  out = out.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
    final code = int.tryParse(m[1] ?? '');
    if (code == null) return m[0] ?? '';
    return String.fromCharCode(code);
  });
  // converte codici esadecimali
  out = out.replaceAllMapped(RegExp(r'&#x([0-9A-Fa-f]+);'), (m) {
    final code = int.tryParse(m[1] ?? '', radix: 16);
    if (code == null) return m[0] ?? '';
    return String.fromCharCode(code);
  });
  return out;
}

// servizio per fetch delle domande da API
class TriviaService {
  static const String base = 'https://opentdb.com';

  static Future<List<Question>> fetchQuestions({int amount = 5, String difficulty = '', int category = 0}) async {
    final sb = StringBuffer();
    sb.write('$base/api.php?amount=$amount&type=multiple'); // URL base
    if (difficulty.isNotEmpty) sb.write('&difficulty=$difficulty'); // filtro difficoltà
    if (category > 0) sb.write('&category=$category'); // filtro categoria

    final uri = Uri.parse(sb.toString());
    final jsonData = await NetworkUtil.getJson(uri) as Map<String, dynamic>;
    if (jsonData['response_code'] != 0) throw Exception('No questions available.');

    final results = jsonData['results'] as List<dynamic>;
    final rnd = Random(); // random per shuffle opzioni
    return results.map((item) {
      final questionText = htmlUnescape(item['question'] as String? ?? '');
      final correct = htmlUnescape(item['correct_answer'] as String? ?? '');
      final incorrect = (item['incorrect_answers'] as List<dynamic>? ?? [])
          .map((e) => htmlUnescape(e as String))
          .toList();
      final options = List<String>.from(incorrect)..add(correct);
      options.shuffle(rnd); // mescola le opzioni
      return Question(text: questionText, options: options, correct: correct);
    }).toList();
  }
}

// widget principale con tabs (Home e Gioca)
class MainTabs extends StatefulWidget {
  const MainTabs({super.key, required this.title});
  final String title;

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _index = 0; // indice tab selezionata
  final List<Widget> _pages = [
    const HomePage(),
    const StartQuizPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Game'),
        backgroundColor: const Color(0xFF3B7A57),
      ),
      body: _pages[_index], // mostra la tab corrente
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i), // cambia tab
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.play_arrow), label: 'Gioca'),
        ],
      ),
    );
  }
}

// widget HomePage con testo di benvenuto
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Benvenuto nel Quiz Game!\nVai su "Gioca" per iniziare.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20),
      ),
    );
  }
}

// pagina impostazioni quiz (numero domande e difficoltà)
class StartQuizPage extends StatefulWidget {
  const StartQuizPage({super.key});

  @override
  State<StartQuizPage> createState() => _StartQuizPageState();
}

class _StartQuizPageState extends State<StartQuizPage> {
  int _amount = 5; // numero domande
  String _difficulty = ''; // difficoltà scelta

  void _startQuiz() {
    Navigator.of(context).pushNamed('/quiz', arguments: {'amount': _amount, 'difficulty': _difficulty});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Impostazioni Quiz', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Row(
          children: [
            const Text('Numero domande:'),
            const SizedBox(width: 10),
            DropdownButton<int>(
              value: _amount,
              items: [5, 10, 15].map((n) => DropdownMenuItem(value: n, child: Text('$n'))).toList(),
              onChanged: (v) => setState(() => _amount = v ?? 5),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('Difficoltà:'),
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: _difficulty,
              items: const [
                DropdownMenuItem(value: '', child: Text('Qualsiasi')),
                DropdownMenuItem(value: 'easy', child: Text('Facile')),
                DropdownMenuItem(value: 'medium', child: Text('Media')),
                DropdownMenuItem(value: 'hard', child: Text('Difficile')),
              ],
              onChanged: (v) => setState(() => _difficulty = v ?? ''),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Center(
          child: ElevatedButton.icon(
            onPressed: _startQuiz, // avvia quiz
            icon: const Icon(Icons.play_arrow),
            label: const Text('Avvia Quiz'),
          ),
        ),
      ]),
    );
  }
}

// schermata quiz vera e propria
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = []; // lista domande
  int _index = 0; // indice domanda corrente
  int _score = 0; // punteggio
  bool _locked = false; // true se scelta bloccata
  bool _loading = true; // true se in caricamento
  String? _selected; // opzione selezionata

  int _amount = 5;
  String _difficulty = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // recupera parametri da route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _amount = args['amount'] as int? ?? _amount;
      _difficulty = args['difficulty'] as String? ?? _difficulty;
    }
    _fetchQuestions(); // fetch delle domande
  }

  Future<void> _fetchQuestions() async {
    setState(() {
      _loading = true;
      _selected = null;
    });
    try {
      final qs = await TriviaService.fetchQuestions(amount: _amount, difficulty: _difficulty);
      setState(() => _questions = qs);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _select(String scelta) {
    if (_locked) return;
    setState(() {
      _locked = true;
      _selected = scelta;
      if (scelta == _questions[_index].correct) _score++; // incremento punteggio se corretto
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (_index + 1 >= _questions.length) {
        // fine quiz, vai a risultato
        Navigator.of(context).pushReplacementNamed('/result', arguments: {'score': _score, 'total': _questions.length});
      } else {
        setState(() {
          _index++;
          _locked = false;
          _selected = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_questions.isEmpty) {
      // caso nessuna domanda disponibile
      return Container(
        color: const Color(0xFFDFFFE0),
        child: Center(
          child: Text(
            'Nessuna domanda disponibile',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800,
            ),
          ),
        ),
      );
    }

    final q = _questions[_index]; // domanda corrente
    return Scaffold(
      appBar: AppBar(
        title: Text('Domanda ${_index + 1} / ${_questions.length}'),
        backgroundColor: const Color(0xFF3B7A57),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.text, style: const TextStyle(fontSize: 20)), // testo domanda
            const SizedBox(height: 20),
            ...q.options.map((o) {
              Color btnColor = Colors.green.shade200;
              if (_locked) {
                if (o == q.correct) btnColor = Colors.green; // verde se corretto
                if (_selected == o && o != q.correct) btnColor = Colors.red; // rosso se sbagliato
              }
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  onPressed: _locked ? null : () => _select(o),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: btnColor,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(o),
                ),
              );
            }),
            const Spacer(),
            Text('Punteggio: $_score', style: const TextStyle(fontWeight: FontWeight.bold)), // punteggio corrente
          ],
        ),
      ),
    );
  }
}

// schermata risultato
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final score = args?['score'] as int? ?? 0;
    final total = args?['total'] as int? ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Risultato'), backgroundColor: const Color(0xFF3B7A57)),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Hai totalizzato', style: TextStyle(fontSize: 20)),
          Text('$score / $total', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacementNamed('/'), // torna alla home
            child: const Text('Torna alla Home'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacementNamed('/quiz', arguments: {'amount': total, 'difficulty': ''}), // ricomincia quiz
            child: const Text('Ricomincia'),
          ),
        ]),
      ),
    );
  }
}
