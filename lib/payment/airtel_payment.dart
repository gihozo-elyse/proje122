import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AirtelPaymentScreen extends StatefulWidget {
  final double amount;

  const AirtelPaymentScreen({super.key, required this.amount});

  @override
  _AirtelPaymentScreenState createState() => _AirtelPaymentScreenState();
}

class _AirtelPaymentScreenState extends State<AirtelPaymentScreen> {
  final TextEditingController phoneController = TextEditingController();
  String? errorMessage;

  Future<String?> _getAccessToken() async {
    const url = "https://openapi.airtel.africa/auth/oauth2/token";
    final headers = {
      "Content-Type": "application/json",
    };
    final body = jsonEncode({
      "client_id": "YOUR_CLIENT_ID",
      "client_secret": "YOUR_CLIENT_SECRET",
      "grant_type": "client_credentials"
    });

    final response = await http.post(Uri.parse(url), headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["access_token"];
    } else {
      setState(() {
        errorMessage = "Failed to get access token: ${response.body}";
      });
      return null;
    }
  }

  Future<void> processAirtelPayment() async {
    final accessToken = await _getAccessToken();
    if (accessToken == null) return;

    const url = "https://openapi.airtel.africa/merchant/v1/payments/";
    final headers = {
      "Content-Type": "application/json",
      "X-Country": "RW",
      "Authorization": "Bearer $accessToken",
    };

    final phoneNumber = phoneController.text.trim();
    if (phoneNumber.isEmpty || !phoneNumber.startsWith("2507")) {
      setState(() {
        errorMessage = "Please enter a valid Airtel Rwanda number (2507XXXXXXXX)";
      });
      return;
    }

    final body = jsonEncode({
      "reference": "BusTicket123",
      "subscriber": {"country": "RW", "msisdn": phoneNumber},
      "transaction": {"amount": widget.amount.toString(), "currency": "RWF"},
    });

    final response = await http.post(Uri.parse(url), headers: headers, body: body);

    if (response.statusCode == 200) {
      setState(() {
        errorMessage = "Payment Successful ✅";
      });
    } else {
      setState(() {
        errorMessage = "Payment Failed: ${response.body}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Airtel Money Payment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Enter Airtel Number (2507XXXXXXXX)",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: processAirtelPayment,
              child: const Text("Confirm & Pay"),
            ),
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(errorMessage!, style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
