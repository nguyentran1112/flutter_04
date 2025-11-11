import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';

class ESP32CameraStream extends StatefulWidget {
  const ESP32CameraStream({super.key});

  @override
  State<ESP32CameraStream> createState() => _ESP32CameraStreamState();
}

class _ESP32CameraStreamState extends State<ESP32CameraStream> {
  final TextEditingController _urlController =
  TextEditingController(text: 'http://192.168.1.140/stream');
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  String? _currentUrl;

  void _startStream() {
    setState(() {
      _currentUrl = _urlController.text.trim();
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //_activateListeners();
  }

  void _activateListeners() {
    _database.child('ip').onValue.listen((event) {
      final snapshotData = event.snapshot.value as String;
      setState(() {
        _urlController.text = snapshotData;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Camera")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔹 Input field
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: 'Stream URL',
                hintText: 'http://192.168.x.x/stream',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: _startStream,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 🔹 MJPEG stream view
            Expanded(
              child: _currentUrl == null
                  ? const Center(
                child: Text('Enter a stream URL and press play ▶️'),
              )
                  : Mjpeg(
                isLive: true,
                fit: BoxFit.cover,
                stream: _currentUrl!,
                error: (context, error, stack) {
                  return Text('Stream Error: $error');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
