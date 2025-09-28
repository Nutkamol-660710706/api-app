import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AqiPage extends StatefulWidget {
  const AqiPage({super.key});

  @override
  State<AqiPage> createState() => _AqiPageState();
}

class _AqiPageState extends State<AqiPage> {
  String city = "";
  int aqi = 0;
  double temperature = 0;
  String? selectedCity = "";
  Map<String, int> cityAqi = {};

  Future<void> fetchAqi() async {
    final url = Uri.parse(
      "https://api.waqi.info/feed/here/?token=9586b4f23d8357d9b7e8278e045105a7aae5bea3",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        aqi = data["data"]["aqi"];
        city = data["data"]["city"]["name"];
        temperature = (data["data"]["iaqi"]["t"]["v"] as num).toDouble();
      });
    } else {
      throw Exception("Failed to load data");
    }
  }

  String getAqiScale(int aqi) {
    if (aqi <= 50) {
      return "Good";
    } else if (aqi <= 100) {
      return "Moderate";
    } else if (aqi <= 150) {
      return "Unhealthy for Sensitive Groups";
    } else if (aqi <= 200) {
      return "Unhealthy";
    } else if (aqi <= 300) {
      return "Very Unhealthy";
    } else {
      return "Hazardous";
    }
  }

  Color getAqiColor(int aqi) {
    if (aqi <= 50) {
      return Colors.green; // Good
    } else if (aqi <= 100) {
      return Colors.yellow; // Moderate
    } else if (aqi <= 150) {
      return Colors.orange; // Unhealthy for Sensitive Groups
    } else if (aqi <= 200) {
      return Colors.red; // Unhealthy
    } else if (aqi <= 300) {
      return Colors.purple; // Very Unhealthy
    } else {
      return Color.fromARGB(255, 81, 9, 11); // Hazardous
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAqi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBar: AppBar(title: const Text("AQI Example")),
      body: Container(
        // ขยายเต็มจอ
        width: double.infinity,
        height: double.infinity,
        // ใส่พื้นหลังเป็น Gradient
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, // เริ่มจากด้านบน
            end: Alignment.bottomCenter, // ลงไปด้านล่าง
            colors: [
              getAqiColor(aqi), // สีส้มอ่อน
              Color(0xFFFFFFFF), // สีขาว
            ],
          ),
        ),
        child:
            // Padding(
            //   padding: const EdgeInsets.only(top: 25),
            //child:
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      WidgetSpan(
                        child: Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 30,
                        ),
                      ),
                      TextSpan(
                        text: "City: $city",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "$aqi",
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  "Temperature: $temperature °C",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),
                Text("Air Quality", style: const TextStyle(fontSize: 15)),
                Text(
                  getAqiScale(aqi),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                FloatingActionButton(
                  onPressed: fetchAqi,
                  backgroundColor: Colors.green, // สีพื้นหลัง
                  foregroundColor: Colors.white, // สีไอคอน
                  elevation: 8, // ความสูงของเงา
                  highlightElevation: 12, // ความสูงเมื่อกด
                  shape: RoundedRectangleBorder(
                    // ปรับรูปร่าง
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.refresh, size: 32),
                ),
              ],
            ),
      ),
    );
  }
}