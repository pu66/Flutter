import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_ajm/config/config.dart';
import 'package:flutter_ajm/config/internal_config.dart';
import 'package:flutter_ajm/model/respone/trip_get_res.dart';
import 'package:flutter_ajm/pages/profile.dart';
import 'package:flutter_ajm/pages/trip.dart';
import 'package:http/http.dart' as http;

class ShowTripPage extends StatefulWidget {
  int cid = 0;
  ShowTripPage({super.key, required this.cid});
  @override
  State<ShowTripPage> createState() => _ShowtripState();
}

class _ShowtripState extends State<ShowTripPage> {
  String url = '';
  late Future<void> loadData = Future.value();
  List<TripGetRespone> tripGetResponses = [];
  List<TripGetRespone> filteredTrips = [];
  DestinationZone? selectedZone;

  @override
  void initState() {
    super.initState();
    loadData = initConfigAndLoadData();
  }

  Future<void> initConfigAndLoadData() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];
    await loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการทริป'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              log(value);
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(idx: widget.cid),
                  ),
                );
              } else if (value == 'logout') {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Text('ข้อมูลส่วนตัว'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('ออกจากระบบ'),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: FilledButton(
                        onPressed: () =>
                            filterTrips(DestinationZone.DESTINATION_ZONE),

                        child: const Text('ทั้งหมด'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: FilledButton(
                        onPressed: () => filterTrips(DestinationZone.PURPLE),
                        child: const Text('เอเชีย'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: FilledButton(
                        onPressed: () => filterTrips(DestinationZone.EMPTY),
                        child: const Text('ยุโรป'),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: FilledButton(
                        onPressed: () => filterTrips(DestinationZone.FLUFFY),
                        child: const Text('ประเทศไทย'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: FilledButton(
                        onPressed: () =>
                            filterTrips(DestinationZone.DESTINATION_ZONE),
                        child: const Text('เอเชียตะวันออกเฉียงใต้'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: filteredTrips
                      .map(
                        (trip) => Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  trip.name,
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    trip.coverimage != null &&
                                            trip.coverimage.isNotEmpty
                                        ? Image.network(
                                            trip.coverimage,
                                            width: 180,
                                            height: 120,
                                            fit: BoxFit.fill,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return const SizedBox(
                                                    width: 180,
                                                    height: 120,
                                                    child: Center(
                                                      child: Text(
                                                        'ไม่มีรูปภาพ',
                                                      ),
                                                    ),
                                                  );
                                                },
                                          )
                                        : const SizedBox(
                                            width: 180,
                                            height: 120,
                                            child: Center(
                                              child: Text('ไม่มีรูปภาพ'),
                                            ),
                                          ),
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            trip.country ?? 'ไม่มีรายละเอียด',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            '${trip.duration} วัน',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            '${trip.price} บาท',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          FilledButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      TripPage(idx: trip.idx),
                                                ),
                                              );
                                              log('รายละเอียด');
                                            },
                                            child: const Text(
                                              'รายละเอียดเพิ่มเติม',
                                              style: TextStyle(fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void filterTrips(DestinationZone? zone) {
    setState(() {
      selectedZone = zone;
      if (zone == null) {
        filteredTrips = List.from(tripGetResponses); // แสดงทั้งหมด
      } else {
        filteredTrips = tripGetResponses
            .where((trip) => trip.destinationZone == zone)
            .toList(); // กรองตามโซน
      }
    });
  }

  void getTrips() async {
    var res = await http.get(Uri.parse('$API_ENDPOINT/trips'));
    log(res.body);
    setState(() {
      tripGetResponses = tripGetResponseFromJson(res.body);
    });
    log(tripGetResponses.length.toString());
  }

  Future<void> loadDataAsync() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];

    var res = await http.get(Uri.parse('$API_ENDPOINT/trips'));
    log(res.body);
    tripGetResponses = tripGetResponseFromJson(res.body);
    log(tripGetResponses.length.toString());
    setState(() {});
  }
}
