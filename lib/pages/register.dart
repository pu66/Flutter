import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_ajm/pages/showtrip.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  @override
  Widget build(BuildContext context) {
    String text = '';
    int number = 0;
    String phoneNo = '';
    TextEditingController phoneNoCtl = TextEditingController();
    TextEditingController nameCtl = TextEditingController();
    TextEditingController emailCtl = TextEditingController();
    TextEditingController passwordNoCtl = TextEditingController();
    TextEditingController passwordNoCtl2 = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('ลงทะเบียนสมาชิกใหม่')),
      body: Container(
        margin: EdgeInsets.all(20.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: nameCtl,
                keyboardType: TextInputType.name,
                decoration: const InputDecoration(
                  labelText: '  ชื่อ-นามสกุล',
                  border: OutlineInputBorder(borderSide: BorderSide(width: 1)),
                ),
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: phoneNoCtl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'หมายเลขโทรศัพท์',
                  border: OutlineInputBorder(borderSide: BorderSide(width: 1)),
                ),
              ),
            ),
            SizedBox(height: 10.0),
            SizedBox(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: TextField(
                      controller: emailCtl,
                      keyboardType: TextInputType.text,
                      decoration: const InputDecoration(
                        labelText: 'อีเมล',

                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: passwordNoCtl,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'password',
                  border: OutlineInputBorder(borderSide: BorderSide(width: 1)),
                ),
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: passwordNoCtl2,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'ยืนยันรหัสผ่าน',
                  border: OutlineInputBorder(borderSide: BorderSide(width: 1)),
                ),
              ),
            ),
            SizedBox(height: 20.0),
            Column(
              children: [
                SizedBox(
                  child: FilledButton(
                    onPressed: () {
                      login();
                      log('This is the login button');
                    },
                    child: const Text(
                      'สมัครสมาชิก',
                      style: TextStyle(fontSize: 16.0),
                    ),
                  ),
                ),
                SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      child: const Text(
                        'หากมีบัญชีอยู่แล้ว',
                        style: TextStyle(fontSize: 16.0),
                      ),
                    ),

                    SizedBox(
                      child: TextButton(
                        onPressed: () {
                          login();
                          log('This is the login button');
                        },
                        child: const Text(
                          'เข้าสู่ระบบ',
                          style: TextStyle(fontSize: 16.0),
                        ),
                      ),
                    ),

                    // Image.asset('assets/images/image.png'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void register() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void login() {
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => const ShowTripPage()),
    // );
  }
}
