import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isSyncing = false;
  final _random = Random();

  // Week 5 Task: Asynchronous Stream Controller to pipe mock data updates
  late StreamController<Map<String, String>> _sensorStreamController;

  @override
  void initState() {
    super.initState();
    _sensorStreamController = StreamController<Map<String, String>>();
    _startMockSensorBroadcast();
  }

  // Generates fluctuating farming environment values every 3 seconds
  void _startMockSensorBroadcast() {
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_sensorStreamController.isClosed) {
        _sensorStreamController.add({
          'moisture': '${_random.nextInt(15) + 35}%',
          'temperature': '${(_random.nextDouble() * 4 + 24).toStringAsFixed(1)}°C',
          'humidity': '${_random.nextInt(10) + 60}%',
          'light': '${_random.nextInt(200) + 750} lx',
        });
      }
    });
  }

  @override
  void dispose() {
    _sensorStreamController.close();
    super.dispose();
  }

  void _triggerTelemetrySync() async {
    setState(() => _isSyncing = true);
    // Week 5 Task: Asynchronous delayed processing simulation
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isSyncing = false);
      Navigator.pushNamed(context, '/sync_details');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Farm Hub 🌾', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 28),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          )
        ],
      ),
      body: StreamBuilder<Map<String, String>>(
          stream: _sensorStreamController.stream,
          initialData: const {
            'moisture': '42%',
            'temperature': '26.8°C',
            'humidity': '65%',
            'light': '850 lx'
          },
          builder: (context, snapshot) {
            var data = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Real-Time Crop Diagnostics',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _buildSensorCard('Soil Moisture', data['moisture']!, Icons.water_drop, Colors.blue),
                        _buildSensorCard('Temperature', data['temperature']!, Icons.thermostat, Colors.orange),
                        _buildSensorCard('Humidity', data['humidity']!, Icons.cloud, Colors.teal),
                        _buildSensorCard('Light Level', data['light']!, Icons.wb_sunny, Colors.amber),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isSyncing ? null : _triggerTelemetrySync,
                    icon: _isSyncing
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.sync, color: Colors.white),
                    label: Text(
                      _isSyncing ? 'Syncing Node Metrics...' : 'Sync Data Now',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _buildSensorCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}