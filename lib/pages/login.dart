import 'dart:convert';
import 'dart:developer';
import 'package:flutter_ajm/config/config.dart';
import 'package:flutter_ajm/config/internal_config.dart';
import 'package:flutter_ajm/model/request/customer_login_post_req.dart';
import 'package:flutter_ajm/model/respone/customer_login_post_res.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_ajm/pages/register.dart';
import 'package:flutter_ajm/pages/showtrip.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String text = '';
  String url = '';
  int number = 0;
  String phoneNo = '';
  TextEditingController phoneNoCtl = TextEditingController();
  TextEditingController passwordCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Configuration.getConfig().then((config) {
      url = config['apiEndpoint'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Page')),

      body: Container(
        margin: EdgeInsets.all(20.0),
        child: Column(
          children: [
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
                      controller: passwordCtl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'รหัสผ่าน',

                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.0),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    child: TextButton(
                      onPressed: register,
                      child: const Text(
                        'ลงทะเบียนใหม่',
                        style: TextStyle(fontSize: 16.0),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: SizedBox(
                    child: FilledButton(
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
                ),

                // Image.asset('assets/images/image.png'),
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

  //http://172.20.10.2:3000
  void login() async {
    var data = {"phone": "0817399999", "password": "1111"};
    CustomerLoginPostRequest req = CustomerLoginPostRequest(
      phone: phoneNoCtl.text,
      password: passwordCtl.text,
    );
    http
        .post(
          Uri.parse("$API_ENDPOINT/customers/login"),
          headers: {"Content-Type": "application/json; charset=utf-8"},
          body: customerLoginPostRequestToJson(req),
        )
        .then((value) {
          log(value.body);
          CustomerLoginPostResponse customerLoginPostResponse =
              customerLoginPostResponseFromJson(value.body);
          log(customerLoginPostResponse.customer.fullname);
          log(customerLoginPostResponse.customer.email);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ShowTripPage(cid: customerLoginPostResponse.customer.idx),
            ),
          );
        })
        .catchError((error) {
          log('Error $error');
        });
  }
}
