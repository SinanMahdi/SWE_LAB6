import 'package:flutter/material.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/screens/filtered_hospitals_screen.dart';

String formatEnumName(String name) {
  return name[0].toUpperCase() + name.substring(1).toLowerCase();
}

class HospitalSearchScreen extends StatefulWidget {
  const HospitalSearchScreen({super.key});
  @override
  State<HospitalSearchScreen> createState() => _HospitalSearchScreenState();
}

class _HospitalSearchScreenState extends State<HospitalSearchScreen> {
  final TextEditingController _hospitalNameController = TextEditingController();
  Divisions? _selectedDivision;
  Districts? _selectedDisTrict;

  DirectoryQuery _buildQuery() => DirectoryQuery(
        division: _selectedDivision,
        district: _selectedDisTrict,
        name: _hospitalNameController.text,
        perPage: 50,
      );

  Widget _buildClearableDropdown<T>({
    required String label,
    required T? selectedValue,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: DropdownButton<T>(
              isExpanded: true,
              underline: const SizedBox(),
              value: selectedValue,
              hint: Text(label),
              items: items.map((item) {
                return DropdownMenuItem<T>(
                  value: item,
                  child: Text(formatEnumName(item.toString().split('.').last)),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
          if (selectedValue != null)
            GestureDetector(
              onTap: () {
                onChanged(null);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.clear, size: 20, color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search For Nearby Hospitals'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Filter by Location',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),
              const SizedBox(height: 12),

              // Division dropdown with clear button
              _buildClearableDropdown<Divisions>(
                label: 'Select Division',
                selectedValue: _selectedDivision,
                items: Divisions.values,
                onChanged: (value) {
                  setState(() {
                    _selectedDivision = value;
                    _selectedDisTrict = null; // reset district on division change or clear
                  });
                },
              ),

              // District dropdown with clear button
              _buildClearableDropdown<Districts>(
                label: _selectedDisTrict == null
                    ? (_selectedDivision == null ? 'Select District' : 'All')
                    : formatEnumName(_selectedDisTrict!.name),
                selectedValue: _selectedDisTrict,
                items: (_selectedDivision == null
                        ? Districts.values
                        : divisionDistrictMap[_selectedDivision] ?? [])
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDisTrict = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Hospital Name input
              TextField(
                controller: _hospitalNameController,
                maxLength: 50,
                decoration: InputDecoration(
                  labelText: 'Hospital Name',
                  prefixIcon: const Icon(Icons.apartment),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: () {
                  final query = _buildQuery();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FilteredHospitalsScreen(query: query),
                    ),
                  );
                },
                icon: const Icon(Icons.search),
                label: const Text('Search'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
