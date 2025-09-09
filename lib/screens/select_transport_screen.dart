import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:public_transport/screens/schedule_trip_screen.dart';
import 'package:public_transport/screens/login_screen.dart';

class SelectTransportScreen extends StatefulWidget {
  final String? from;
  final String? to;

  const SelectTransportScreen({super.key, this.from, this.to});

  @override
  _SelectTransportScreenState createState() => _SelectTransportScreenState();
}

class _SelectTransportScreenState extends State<SelectTransportScreen> {
  final List<String> districts = [
    'Gasabo', 'Kicukiro', 'Nyarugenge',
    'Bugesera', 'Gatsibo', 'Kayonza', 'Kirehe', 'Ngoma', 'Nyagatare', 'Rwamagana',
    'Burera', 'Gakenke', 'Gicumbi', 'Musanze', 'Rulindo',
    'Gisagara', 'Huye', 'Kamonyi', 'Muhanga', 'Nyamagabe', 'Nyanza', 'Nyaruguru', 'Ruhango',
    'Karongi', 'Ngororero', 'Nyabihu', 'Rubavu', 'Rusizi', 'Rutsiro'
  ];

  final List<String> transportCompanies = ['Volcano', 'Virunga', 'Horizon','ritco'];

  String? selectedFrom;
  String? selectedTo;
  String? selectedCompany;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedFrom = prefs.getString('selectedFrom');
      selectedTo = prefs.getString('selectedTo');
      selectedCompany = prefs.getString('selectedCompany');
    });
  }

  Future<void> _savePreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedFrom', selectedFrom!);
    await prefs.setString('selectedTo', selectedTo!);
    await prefs.setString('selectedCompany', selectedCompany!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Transport')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'From'),
              value: selectedFrom,
              items: districts.map((district) {
                return DropdownMenuItem(value: district, child: Text(district));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedFrom = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'To'),
              value: selectedTo,
              items: districts.map((district) {
                return DropdownMenuItem(value: district, child: Text(district));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedTo = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Transport Company'),
              value: selectedCompany,
              items: transportCompanies.map((company) {
                return DropdownMenuItem(value: company, child: Text(company));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCompany = value;
                });
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (selectedFrom != null &&
                    selectedTo != null &&
                    selectedCompany != null) {
                  await _savePreferences(); // 

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScheduleTripScreen(
                        from: selectedFrom!,
                        to: selectedTo!,
                        company: selectedCompany!,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select all fields')),
                  );
                }
              },
              child: const Text('Next'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear(); 
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
