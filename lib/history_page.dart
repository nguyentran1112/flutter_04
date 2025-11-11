import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DatabaseReference _database = FirebaseDatabase.instance.ref('history');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử thiết bị'),
      ),
      body: StreamBuilder(
        stream: _database.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Lỗi khi tải dữ liệu'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;

          if (data == null) {
            return const Center(child: Text('Chưa có lịch sử nào'));
          }

          // Convert map to list và sort theo timestamp giảm dần
          final historyList = data.entries.map((e) {
            final value = e.value as Map<dynamic, dynamic>;
            return {
              'id': e.key,
              'device': value['device'] ?? '',
              'action': value['action'] ?? '',
              'key': value['key'] ?? '',
              'timestamp': value['timestamp'] ?? '',
            };
          }).toList();

          historyList.sort((a, b) =>
              (b['timestamp'] as String).compareTo(a['timestamp'] as String));

          return ListView.builder(
            itemCount: historyList.length,
            itemBuilder: (context, index) {
              final item = historyList[index];
              final timestamp = item['timestamp'];
              String formattedTime = '';
              try {
                final dt = DateTime.parse(timestamp);
                formattedTime =  DateFormat('dd/MM/yyyy HH:mm:ss').format(dt);
              } catch (_) {}

              return ListTile(
                leading: Icon(
                  item['action'] == 'ON' ? Icons.flash_on : Icons.flash_off,
                  color: item['action'] == 'ON' ? Colors.green : Colors.red,
                ),
                title: Text('${item['device']} (${item['key']})'),
                subtitle: Text(formattedTime),
                trailing: Text(
                  item['action'],
                  style: TextStyle(
                    color: item['action'] == 'ON' ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
