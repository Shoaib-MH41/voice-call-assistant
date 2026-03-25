import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Call Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const VoiceCallPage(),
    );
  }
}

class VoiceCallPage extends StatefulWidget {
  const VoiceCallPage({super.key});

  @override
  State<VoiceCallPage> createState() => _VoiceCallPageState();
}

class _VoiceCallPageState extends State<VoiceCallPage> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _recognizedWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  void _startListening() async {
    if (_speechEnabled) {
      setState(() {
        _recognizedWords = '';
      });
      await _speechToText.listen(onResult: _onSpeechResult);
      setState(() {});
    }
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
  }

  void _toggleListening() {
    if (_speechToText.isNotListening) {
      _startListening();
    } else {
      _stopListening();
    }
  }

  void _onSpeechResult(result) {
    setState(() {
      _recognizedWords = result.recognizedWords;
    });

    if (result.finalResult) {
      _processCommand(_recognizedWords);
    }
  }

  void _processCommand(String command) async {
    final lowerCommand = command.toLowerCase();

    // Look for "call [number]"
    final RegExp callRegex = RegExp(r'call\s+([0-9\s]+)');
    final match = callRegex.firstMatch(lowerCommand);

    if (match != null) {
      final String? numberStr = match.group(1);
      if (numberStr != null) {
        final String sanitizedNumber = numberStr.replaceAll(RegExp(r'\s+'), '');
        final Uri launchUri = Uri(
          scheme: 'tel',
          path: sanitizedNumber,
        );
        if (await canLaunchUrl(launchUri)) {
          await launchUrl(launchUri);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not launch dialer')),
            );
          }
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Command not recognized. Try "Call [number]"')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isListening = _speechToText.isListening;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Call Assistant'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                _recognizedWords.isEmpty
                    ? 'Tap the microphone and say "Call [number]"'
                    : 'Heard: $_recognizedWords',
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 60),
            InkWell(
              onTap: _toggleListening,
              customBorder: const CircleBorder(),
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: isListening ? Colors.red : Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  isListening ? Icons.mic : Icons.mic_none,
                  size: 80,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isListening ? 'Listening...' : 'Tap to speak',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
