import 'package:flutter/material.dart';

class AutomationPage extends StatelessWidget {
  const AutomationPage({super.key});

  // Example data for demonstration
  final List<Map<String, dynamic>> automationItems = const [
    {'name': 'Đèn phòng khách', 'status': 'Bật', 'icon': Icons.lightbulb_outline},
    {'name': 'Máy lạnh phòng ngủ', 'status': '24°C', 'icon': Icons.ac_unit},
    {'name': 'Rèm cửa tự động', 'status': 'Đóng', 'icon': Icons.blinds_closed},
    {'name': 'Chế độ an ninh', 'status': 'Đã kích hoạt', 'icon': Icons.security},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Màn hình Tự động hóa'), // Automation Screen Title
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: automationItems.length,
        itemBuilder: (context, index) {
          final item = automationItems[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              leading: Icon(
                item['icon'] as IconData,
                color: Colors.blueAccent,
                size: 30,
              ),
              title: Text(
                item['name'] as String, // Item Name
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Trạng thái: ${item['status']}', // Status
              ),
              trailing: Switch(
                value: item['status'] == 'Bật' || item['status'] == 'Đã kích hoạt',
                onChanged: (bool value) {
                  // TODO: Implement actual state change logic here
                  print('Tắt/Bật cho ${item['name']}: $value');
                },
              ),
              onTap: () {
                // TODO: Navigate to detail page
                print('Xem chi tiết ${item['name']}');
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement logic to add a new automation/device
          print('Thêm thiết bị/tự động hóa mới');
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
