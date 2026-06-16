import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SyncDetailsScreen extends StatefulWidget {
  const SyncDetailsScreen({super.key});

  @override
  State<SyncDetailsScreen> createState() => _SyncDetailsScreenState();
}

class _SyncDetailsScreenState extends State<SyncDetailsScreen> {
  List<dynamic> _apiData = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchCloudData(); // Trigger the network call when the screen opens
  }

  // Week 5 Core Feature: Asynchronous REST API Consumption handling JSON payload
  Future<void> _fetchCloudData() async {
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=5');

    try {
      // Sending an asynchronous HTTP GET request over the internet
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // HTTP 200 means success! Parse the raw JSON text string into a dynamic list
        setState(() {
          _apiData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        // Handles server-side error codes (e.g., 404, 500)
        setState(() {
          _errorMessage = 'Server Error: Status Code ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (error) {
      // Handles client-side errors (e.g., no internet connection)
      setState(() {
        _errorMessage = 'Failed to connect. Check your internet connection.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Week 5: Live API Logs'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // API Connection Status Badge
            Card(
              color: _errorMessage.isEmpty ? Colors.green.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage.isEmpty ? Icons.cloud_done : Icons.cloud_off,
                      color: _errorMessage.isEmpty ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _errorMessage.isEmpty ? 'Connected to External REST API' : 'Connection Failed',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Parsed JSON Responses from Server:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 10),

            // Asynchronous UI handling using state conditions
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.green))
                  : _errorMessage.isNotEmpty
                  ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
                  : ListView.builder(
                itemCount: _apiData.length,
                itemBuilder: (context, index) {
                  final item = _apiData[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        child: Text('#${item['id']}', style: const TextStyle(color: Colors.green)),
                      ),
                      title: const Text('Live Server Data Packet', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        item['title'], // Pulls real live dynamic text from the API JSON response
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}