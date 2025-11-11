import 'dart:async';
import 'package:famer/history_page.dart';
import 'package:famer/view_camera.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Smart Home",
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        brightness: Brightness.light,
      ),
      home: const SmartHomeScreen(),
    );
  }
}

class SmartHomeScreen extends StatefulWidget {
  const SmartHomeScreen({super.key});

  @override
  _SmartHomeScreenState createState() => _SmartHomeScreenState();
}

class _SmartHomeScreenState extends State<SmartHomeScreen> {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Map<String, dynamic> control = {
    "fan": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "led": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "pump1": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "pump2": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "servo1": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "servo2": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
    "pump3": {"data": false, "auto": {"start": "00:00", "end": "00:00"}},
  };

  Map<String, dynamic> data = {
    "humidity": 0,
    "temperature": 0,
  };

  Map<String, int> timerMinutes = {}; // Lưu số phút hẹn giờ cho từng thiết bị
  Map<String, Timer?> activeTimers = {}; // Lưu Timer để có thể hủy khi cần
  int thresholdHumidity = 65;
  int thresholdTemperature = 38;

  final TextEditingController temperatureController =
  TextEditingController(text: '38');

  final TextEditingController humidityController =
  TextEditingController(text: '65');
  @override
  void initState() {
    super.initState();
    _activateListeners();

  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();

  }

  void _showNotificationListen() {
    if ((data['humidity'] ?? 0) > thresholdHumidity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Độ ẩm đã vượt ngưỡng')),
      );
    }
    if ((data['temperature'] ?? 0) > thresholdTemperature) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nhiệt độ đã vượt ngưỡng')),
      );
    }
  }

  void _activateListeners() {
    _database.child('control').onValue.listen((event) {
      final snapshotData = event.snapshot.value as Map?;
      if (snapshotData != null) {
        setState(() {
          control = Map<String, dynamic>.from(snapshotData);
        });
      }
    });

    _database.child('data').onValue.listen((event) {
      final snapshotData = event.snapshot.value as Map?;
      if (snapshotData != null) {

        setState(() {
          data = Map<String, dynamic>.from(snapshotData);
        });

        _showNotificationListen();
      }
    });
  }

  void _updateControl(String key, bool value) {
    setState(() {
      control[key]['data'] = value;
    });
    _database.child('history').push().set({
      "action": value ? 'ON' : 'OFF',
      "device": getDeviceNameByKey(key),
      "key": key,
      "timestamp": DateTime.now().toIso8601String()
    });
  }

  void _showNotification(BuildContext context) async {
    await showDialog(context: context, builder: (context) {
      return StatefulBuilder(builder: (context, setState) => AlertDialog(
        title: const Text("Cài đặt ngưỡng cảnh báo nhiệt độ - độ ẩm"),
        content: Column(
          children: [
            TextField(
              keyboardType: TextInputType.number,
              controller: temperatureController,
              decoration: InputDecoration(
                labelText: 'Ngưỡng nhiệt độ',
                hintText: '38',
                border: const OutlineInputBorder(),

              ),
            ),
            SizedBox(height: 16,),
            TextField(
              keyboardType: TextInputType.number,
              controller: humidityController,
              decoration: InputDecoration(
                labelText: 'Ngưỡng độ ẩm',
                hintText: '38',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Thoát"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                thresholdHumidity = int.tryParse(humidityController.text ?? '0') ?? 0;
                thresholdTemperature = int.tryParse( temperatureController.text ?? '0') ?? 0;
              });
              Navigator.pop(context);
            },
            child: const Text("Lưu"),
          ),
        ],
      ));
    });
  }

  String getDeviceNameByKey(String key) {
    const deviceNameMap = {
      'led': 'Đèn',
      'fan': 'Quạt',
      'pump1': 'Máy bơm nước 1',
      'pump2': 'Máy bơm nước 2',
      'pump3': 'Máy bơm nước 3',
      'servo1': 'Cửa thức ăn',
      'servo2': 'Cửa cuốn',
    };

    return deviceNameMap[key] ?? 'Thiết bị không xác định';
  }
  void _showAutoTimeDialog(BuildContext context) async {
    String? selectedDevice = control.keys.first;

    TimeOfDay? startTime;
    TimeOfDay? endTime;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text("🕒 Cài đặt lịch trình"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<String>(
                  value: selectedDevice,
                  isExpanded: true,
                  items: control.keys.map((key) {
                    return DropdownMenuItem(
                      value: key,
                      child: Text(key.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedDevice = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) setState(() => startTime = picked);
                  },
                  child: Text(startTime == null
                      ? "Chọn thời gian bắt đầu"
                      : "Bắt đầu: ${startTime!.format(context)}"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) setState(() => endTime = picked);
                  },
                  child: Text(endTime == null
                      ? "Chọn thời gian kết thúc"
                      : "Kết thúc: ${endTime!.format(context)}"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Thoát"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (startTime != null && endTime != null) {
                    final formattedStart = _formatTimeOfDay(startTime!);
                    final formattedEnd = _formatTimeOfDay(endTime!);

                    _database
                        .child('control/$selectedDevice/auto/start')
                        .set(formattedStart);
                    _database
                        .child('control/$selectedDevice/auto/end')
                        .set(formattedEnd);

                    Navigator.pop(context);
                  }
                },
                child: const Text("Lưu"),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('🐓 IUH - Tuấn Phú 🐓'),
        ),
        body: Column(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryPage()),
                );
              },
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo.shade400, Colors.indigo.shade200],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.indigo.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Độ ẩm: ${data['humidity']}%   |   Nhiệt độ: ${data['temperature']}°C",
                      style: const TextStyle(
                          fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Giám sát và điều khiển nông trại nuôi gà!",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(16.0),
                crossAxisSpacing: 16.0,
                childAspectRatio: 0.6,
                mainAxisSpacing: 8.0,
                children: [
                  _buildDeviceTile('Đèn', Icons.lightbulb_outline, 'led'),
                  _buildDeviceTile('Quạt', Icons.air, 'fan'),
                  _buildDeviceTile('Máy bơm nước 1', Icons.water, 'pump1'),
                  _buildDeviceTile('Máy bơm nước 2', Icons.water, 'pump2'),
                  _buildDeviceTile('Máy bơm nước 3', Icons.water, 'pump3'),
                  _buildDeviceTile('Cửa thức ăn', Icons.restaurant, 'servo1'),
                  _buildDeviceTile('Cửa cuốn', Icons.restaurant, 'servo2'),

                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // FloatingActionButton(
                  //   heroTag: "auto",
                  //   onPressed: () => _showAutoTimeDialog(context),
                  //   child: const Icon(Icons.auto_mode),
                  // ),
                  FloatingActionButton(
                    heroTag: "auto",
                    onPressed: () => _showNotification(context),
                    child: const Icon(Icons.add_alert),
                  ),
                  FloatingActionButton(
                    heroTag: "auto",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ESP32CameraStream()),
                      );
                    },
                    child: const Icon(Icons.camera),
                  ),
                  // IconButton(icon: const Icon(Icons.refresh), onPressed: () {}),
                  // IconButton(icon: const Icon(Icons.add), onPressed: () {}),
                  // IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _startTimer(String controlKey) {
    final minutes = timerMinutes[controlKey] ?? 0;

    // Nếu có timer cũ thì hủy
    activeTimers[controlKey]?.cancel();

    if (minutes > 0) {
      // Bật thiết bị trước (nếu chưa bật)
      if (!(control[controlKey]?['data'] ?? false)) {
        _updateControl(controlKey, true);
      }

      final duration = Duration(minutes: minutes);
      activeTimers[controlKey] = Timer(duration, () {
        _updateControl(controlKey, false); // tự tắt
        setState(() {
          timerMinutes[controlKey] = 0; // reset
        });
        activeTimers.remove(controlKey);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$controlKey đã được tắt sau $minutes phút')),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⏱️ $controlKey sẽ tự tắt sau $minutes phút')),
      );
    }
  }


  Widget _buildDeviceTile(String title, IconData icon, String? controlKey) {
    bool isOn = controlKey != null
        ? (control[controlKey]?['data'] ?? false)
        : false;

    String autoStart = controlKey != null
        ? (control[controlKey]?['auto']?['start'] ?? '--:--')
        : '--:--';
    String autoEnd = controlKey != null
        ? (control[controlKey]?['auto']?['end'] ?? '--:--')
        : '--:--';

    return GestureDetector(
      onTap: () {
        if (controlKey != null) {
          _updateControl(controlKey, !isOn);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isOn ? Colors.indigo.shade400 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isOn ? Colors.indigo.withOpacity(0.4) : Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (controlKey != null)
              Column(
                children: [
                  Slider(
                    value: (timerMinutes[controlKey] ?? 0).toDouble(),
                    min: 0,
                    max: 30,
                    divisions: 30,
                    label: (timerMinutes[controlKey] ?? 0) == 0
                        ? 'Tắt hẹn giờ'
                        : '${timerMinutes[controlKey]} phút',
                    onChanged: (value) {
                      setState(() {
                        timerMinutes[controlKey] = value.toInt();
                      });
                    },
                  ),
                  if ((timerMinutes[controlKey] ?? 0) > 0)
                    ElevatedButton(
                      onPressed: () => _startTimer(controlKey!),
                      child: const Text("Bắt đầu hẹn giờ"),
                    ),
                ],
              ),
            Icon(icon, size: 50, color: isOn ? Colors.white : Colors.black54),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isOn ? Colors.white : Colors.black87,
              ),
            ),
            // if (controlKey != null)
            //   Text(
            //     "Auto: $autoStart - $autoEnd",
            //     style: TextStyle(
            //       fontSize: 12,
            //       color: isOn ? Colors.white70 : Colors.black54,
            //     ),
            //   ),
            if (controlKey != null)
              Switch(
                activeThumbColor: Colors.white,
                value: isOn,
                onChanged: (value) => _updateControl(controlKey, value),
              ),
          ],
        ),
      ),
    );
  }
}
