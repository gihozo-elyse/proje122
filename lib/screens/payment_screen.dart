import 'package:flutter/material.dart';
import 'package:public_transport/payment/mtn_payment.dart';
import 'package:public_transport/payment/airtel_payment.dart';

class PaymentScreen extends StatelessWidget {
  final String district;
  final double amount;

  const PaymentScreen({super.key, required this.district, required this.amount});

  
  List<String> getAvailableMethods(String district) {
    Map<String, List<String>> paymentOptions = {
      "Kigali": ["MTN", "Airtel"],
      "Huye": ["MTN"],
      "Musanze": ["Airtel"],
    };

    return paymentOptions[district] ?? ["MTN", "Airtel"]; 
  }

  @override
  Widget build(BuildContext context) {
    final availableMethods = getAvailableMethods(district);

    return Scaffold(
      appBar: AppBar(title: const Text("Select Payment Method")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Available Payment Methods in $district",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            
            if (availableMethods.contains("MTN"))
              ElevatedButton(
                onPressed: () {
                  if (amount > 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MTNPaymentScreen(amount: amount,
  apiUser: "your-generated-api-user",
  apiKey: "your-generated-api-key",
  subscriptionKey: "your-primary-or-secondary-key",
),),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Invalid amount!")),
                    );
                  }
                },
                child: const Text("Pay with MTN Mobile Money"),
              ),

            const SizedBox(height: 10),

            
            if (availableMethods.contains("Airtel"))
              ElevatedButton(
                onPressed: () {
                  if (amount > 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AirtelPaymentScreen(amount: amount)),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Invalid amount!")),
                    );
                  }
                },
                child: const Text("Pay with Airtel Money"),
              ),
          ],
        ),
      ),
    );
  }
}
