import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class MTNPaymentScreen extends StatefulWidget {
  final double amount;
  final String apiUser;
  final String apiKey;
  final String subscriptionKey;

  const MTNPaymentScreen({
    super.key,
    required this.amount,
    required this.apiUser,
    required this.apiKey,
    required this.subscriptionKey,
  });

  @override
  _MTNPaymentScreenState createState() => _MTNPaymentScreenState();
}

class _MTNPaymentScreenState extends State<MTNPaymentScreen> {
  final TextEditingController phoneController = TextEditingController();
  String? errorMessage;

  Future<String?> _getAccessToken() async {
    const url = "https://sandbox.momodeveloper.mtn.com/collection/token/";

    final headers = {
      "Ocp-Apim-Subscription-Key": widget.subscriptionKey,
      "Authorization": "Basic ${base64Encode(utf8.encode('${widget.apiUser}:${widget.apiKey}'))}",
      "Content-Type": "application/json",
    };

    final response = await http.post(Uri.parse(url), headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["access_token"];
    } else {
      setState(() {
        errorMessage = "❌ Failed to get access token: ${response.body}";
      });
      return null;
    }
  }

  Future<void> processMTNPayment() async {
    final accessToken = await _getAccessToken();
    if (accessToken == null) return;

    final transactionId = const Uuid().v4();

    final url = Uri.parse("https://sandbox.momodeveloper.mtn.com/collection/v1_0/requesttopay");
    final phoneNumber = phoneController.text.trim();

    if (phoneNumber.isEmpty || !phoneNumber.startsWith("25078")) {
      setState(() {
        errorMessage = "⚠️ Please enter a valid MTN Rwanda number (25078XXXXXXX)";
      });
      return;
    }

    final headers = {
      "Authorization": "Bearer $accessToken",
      "X-Reference-Id": transactionId,
      "X-Target-Environment": "sandbox",
      "Ocp-Apim-Subscription-Key": widget.subscriptionKey,
      "Content-Type": "application/json",
    };

    final body = jsonEncode({
      "amount": widget.amount.toString(),
      "currency": "RWF",
      "externalId": "123456",
      "payer": {
        "partyIdType": "MSISDN",
        "partyId": phoneNumber,
      },
      "payerMessage": "Bus Ticket Payment",
      "payeeNote": "Thanks for using our app",
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 202) {
      setState(() {
        errorMessage = "✅ Payment Request Sent. Check your phone to approve.";
      });
    } else {
      setState(() {
        errorMessage = "❌ Payment Failed: ${response.body}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MTN MoMo Payment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Enter MTN Number (25078XXXXXXX)",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: processMTNPayment,
              child: const Text("Confirm & Pay"),
            ),
            const SizedBox(height: 20),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}
