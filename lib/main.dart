import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'H.M.N Quiz',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1117),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD4AF37)),
      ),
      home: const StagesScreen(),
    );
  }
}

class WatermarkBackground extends StatelessWidget {
  final Widget child;
  const WatermarkBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF141821), Color(0xFF0B0D12)],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.06,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.6,
                ),
                itemBuilder: (_, __) => Center(
                  child: Transform.rotate(
                    angle: -0.35,
                    child: const Text(
                      'H.M.N',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class StagesScreen extends StatefulWidget {
  const StagesScreen({super.key});

  @override
  State<StagesScreen> createState() => _StagesScreenState();
}

class _StagesScreenState extends State<StagesScreen> {
  List<dynamic> allQuestions = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    final raw = await rootBundle.loadString('assets/questions.json');
    setState(() {
      allQuestions = json.decode(raw) as List<dynamic>;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const stageSize = 50;
    final totalStages = loading ? 10 : (allQuestions.length / stageSize).ceil().clamp(1, 10);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تحدي H.M.N - 500 سؤال'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        body: WatermarkBackground(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: totalStages,
                  itemBuilder: (context, index) {
                    final start = index * stageSize;
                    final end = (start + stageSize).clamp(0, allQuestions.length);
                    final stageQuestions = allQuestions.sublist(start, end);

                    return Card(
                      color: const Color(0xFF1A1F2B).withOpacity(0.92),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          child: Text('${index + 1}'),
                        ),
                        title: Text('المرحلة ${index + 1}'),
                        subtitle: Text('عدد الأسئلة: ${stageQuestions.length}'),
                        trailing: const Icon(Icons.arrow_back_ios_new),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(
                              stageNumber: index + 1,
                              questions: stageQuestions,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  final int stageNumber;
  final List<dynamic> questions;
  const QuizScreen({super.key, required this.stageNumber, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int score = 0;

  void answer(int selectedIndex) {
    final correct = widget.questions[currentIndex]['answer'] as int;
    if (selectedIndex == correct) score++;

    if (currentIndex + 1 < widget.questions.length) {
      setState(() => currentIndex++);
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: Text('انتهت المرحلة ${widget.stageNumber}'),
          content: Text('نتيجتك: $score من ${widget.questions.length}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('العودة للمراحل'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[currentIndex];
    final options = List<String>.from(q['options'] as List);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('المرحلة ${widget.stageNumber} (${currentIndex + 1}/${widget.questions.length})'),
          backgroundColor: Colors.transparent,
        ),
        body: WatermarkBackground(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('النقاط: $score', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 16)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1F2B).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.4)),
                  ),
                  child: Text(q['q'] as String, style: const TextStyle(fontSize: 20, height: 1.4)),
                ),
                const SizedBox(height: 20),
                ...List.generate(options.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF232A3B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => answer(i),
                      child: Text(options[i], style: const TextStyle(fontSize: 16)),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
