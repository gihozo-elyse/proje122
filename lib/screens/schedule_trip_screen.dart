import 'package:flutter/material.dart';
import 'package:public_transport/screens/payment_screen.dart';

class ScheduleTripScreen extends StatefulWidget {
  final String from;
  final String to;
  final String company;

  const ScheduleTripScreen({
    super.key,
    required this.from,
    required this.to,
    required this.company,
  });

  @override
  _ScheduleTripScreenState createState() => _ScheduleTripScreenState();
}

class _ScheduleTripScreenState extends State<ScheduleTripScreen> {
  final List<String> availableTimes = List.generate(
    37,
    (index) {
      int hour = 5 + (index ~/ 2);
      int minute = (index % 2) * 30;
      String period = hour < 12 ? 'AM' : 'PM';

      int displayHour = (hour > 12) ? hour - 12 : hour;
      if (displayHour == 0) displayHour = 12;

      return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
    },
  );

  String? selectedTime;
  int seatsAvailable = 28;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Your Trip')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'From: ${widget.from} → To: ${widget.to}\nCompany: ${widget.company}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Select Time'),
              value: selectedTime,
              items: availableTimes.map((time) {
                return DropdownMenuItem(value: time, child: Text(time));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedTime = value;
                  seatsAvailable = (seatsAvailable > 0) ? seatsAvailable - 1 : 0;
                });
              },
            ),
            const SizedBox(height: 20),

            Text(
              'Seats Available: $seatsAvailable',
              style: TextStyle(
                fontSize: 16,
                color: seatsAvailable > 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                if (selectedTime != null) {
                  if (seatsAvailable > 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(
                          district: widget.from,
                          amount: 1500.0,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('No seats available, please select another time.')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a time')),
                  );
                }
              },
              child: const Text('Confirm Trip'),
            ),
          ],
        ),
      ),
    );
  }
}
