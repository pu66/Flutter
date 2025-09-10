import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_ajm/config/config.dart';
import 'package:flutter_ajm/model/respone/trip_id_get_res.dart';
import 'package:http/http.dart' as http;

class TripPage extends StatefulWidget {
  int idx = 0;
  TripPage({super.key, required this.idx});
  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  String url = '';
  // Create late variables
  late TripIdxGetResponse tripIdxGetResponse;
  late Future<void> loadData = Future.value();

  @override
  void initState() {
    super.initState();
    // Call async function
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // Loding data with FutureBuilder
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          // Loading...
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          // Load Done
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tripIdxGetResponse.coverimage.isNotEmpty
                    ? Image.network(
                        tripIdxGetResponse.coverimage,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 200,
                            child: Center(child: Text('ไม่มีรูปภาพ')),
                          );
                        },
                      )
                    : const SizedBox(
                        height: 200,
                        child: Center(child: Text('ไม่มีรูปภาพ')),
                      ),

                const SizedBox(height: 16),

                // ชื่อทริป
                Text(
                  tripIdxGetResponse.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // ประเทศ
                Text(
                  "ประเทศ: ${tripIdxGetResponse.country}",
                  style: const TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 8),

                // ระยะเวลา + ราคา
                Text(
                  "ระยะเวลา: ${tripIdxGetResponse.duration} วัน",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "ราคา: ${tripIdxGetResponse.price} บาท",
                  style: const TextStyle(fontSize: 16, color: Colors.green),
                ),

                const SizedBox(height: 16),

                // รายละเอียด
                Text(
                  tripIdxGetResponse.detail,
                  style: const TextStyle(fontSize: 14),
                ),
                FilledButton(
                  onPressed: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) =>
                    //         TripPage(idx: trip.idx),
                    //   ),
                    // );
                    log('จองเลย');
                  },
                  child: const Text('จองเลย', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> loadDataAsync() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];
    var res = await http.get(Uri.parse('$url/trips/${widget.idx}'));
    log(res.body);
    tripIdxGetResponse = tripIdxGetResponseFromJson(res.body);
    setState(() {});
  }
}
