import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_ajm/config/config.dart';
import 'package:flutter_ajm/model/respone/customer_idx_get_res.dart';
import 'package:http/http.dart' as http;

class ProfilePage extends StatefulWidget {
  final int idx;
  ProfilePage({super.key, required this.idx});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<void> loadData;
  CustomerIdxGetResponse? customerIdxGetResponse; // nullable

  final TextEditingController nameCtl = TextEditingController();
  final TextEditingController phoneCtl = TextEditingController();
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController coverCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ข้อมูลส่วนตัว'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              log(value);
              if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (context) => SimpleDialog(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'ยืนยันการยกเลิกสมาชิก?',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('ปิด'),
                          ),
                          FilledButton(
                            onPressed: () {
                              delete;
                            },
                            child: const Text('ยืนยัน'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('ยกเลิกสมาชิก'),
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

          if (customerIdxGetResponse == null) {
            return const Center(child: Text('ไม่พบข้อมูลลูกค้า'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: customerIdxGetResponse!.image.isNotEmpty
                      ? Image.network(
                          customerIdxGetResponse!.image,
                          width: 150,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person, size: 150),
                        )
                      : const Icon(Icons.person, size: 150),
                ),
                const SizedBox(height: 16),
                const Text('ชื่อ-นามสกุล'),
                TextField(controller: nameCtl),
                const SizedBox(height: 8),
                const Text('เบอร์โทร'),
                TextField(controller: phoneCtl),
                const SizedBox(height: 8),
                const Text('Email'),
                TextField(controller: emailCtl),
                const SizedBox(height: 16),

                TextField(
                  controller: coverCtl,
                  decoration: const InputDecoration(labelText: 'Cover image'),
                ),
                const SizedBox(height: 16),

                Center(
                  child: FilledButton(
                    onPressed: update,
                    child: const Text(
                      'บันทึกข้อมูล',
                      style: TextStyle(fontSize: 16.0),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void update() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];

    var json = {
      "fullname": nameCtl.text,
      "phone": phoneCtl.text,
      "email": emailCtl.text,
      "image": coverCtl.text,
    };
    try {
      var res = await http.put(
        Uri.parse('$url/customers/${widget.idx}'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(json),
      );
      log(res.body);
      var result = jsonDecode(res.body);
      // Need to know json's property by reading from API Tester

      if (res.statusCode == 200) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('สำเร็จ'),
            content: const Text('บันทึกข้อมูลเรียบร้อย'),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(context); // ปิด Dialog
                },
                child: const Text('ปิด'),
              ),
            ],
          ),
        );
      } else {
        // แสดง error จาก API
        log('Error: ${result['message']}');
      }
    } catch (err) {
      log(err.toString());
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ผิดพลาด'),
          content: Text('บันทึกข้อมูลไม่สำเร็จ ' + err.toString()),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('ปิด'),
            ),
          ],
        ),
      );
    }
  }

  void delete() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];
    try {
      var res = await http.delete(Uri.parse('$url/customers/${widget.idx}'));
      log(res.statusCode.toString());

      if (res.statusCode == 200) {
        // แสดง dialog ลบสำเร็จ
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('สำเร็จ'),
            content: const Text('ลบข้อมูลสำเร็จ'),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text('ปิด'),
              ),
            ],
          ),
        );
      } else {
        // แสดง dialog ลบไม่สำเร็จ
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('ผิดพลาด'),
            content: const Text('ลบข้อมูลไม่สำเร็จ'),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('ปิด'),
              ),
            ],
          ),
        );
      }
    } catch (err) {
      log(err.toString());
    }
  }

  Future<void> loadDataAsync() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];
    var res = await http.get(Uri.parse('$url/customers/${widget.idx}'));
    log(res.body);

    customerIdxGetResponse = customerIdxGetResponseFromJson(res.body);

    nameCtl.text = customerIdxGetResponse!.fullname;
    phoneCtl.text = customerIdxGetResponse!.phone;
    emailCtl.text = customerIdxGetResponse!.email;
    coverCtl.text = customerIdxGetResponse!.coverimage;

    setState(() {});
  }
}
