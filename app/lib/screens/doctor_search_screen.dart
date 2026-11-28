import 'package:flutter/material.dart';
import 'package:healthfinder/data/doctors_list.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/screens/filtered_doctors_screen.dart';

String formatEnumValue(String enumName) {
  if (enumName.isEmpty) return '';
  return enumName
      .replaceAll('_', ' ')
      .split(' ')
      .map((word) => word.toLowerCase() == 'ent'
          ? 'ENT'
          : word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  final TextEditingController _doctorNameController = TextEditingController();

  Divisions? _selectedDivision;
  Districts? _selectedDisTrict;
  DoctorSpeciality? _selectedSpeciality;

  List<Doctor> getFilteredDoctors() {
    final enteredName = _doctorNameController.text.trim().toLowerCase();

    return sampleDoctors.where((doctor) {
      final matchesDivision =
          _selectedDivision == null || doctor.division == _selectedDivision;
      final matchesDistrict =
          _selectedDisTrict == null || doctor.district == _selectedDisTrict;
      final matchesSpeciality = _selectedSpeciality == null ||
          doctor.speciality == _selectedSpeciality;
      final matchesName = enteredName.isEmpty ||
          doctor.name.toLowerCase().contains(enteredName);

      return matchesDivision &&
          matchesDistrict &&
          matchesSpeciality &&
          matchesName;
    }).toList();
  }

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
                  child: Text(formatEnumValue(item.toString().split('.').last)),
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
        title: const Text('Find a Doctor'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Filter by Location & Specialty',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),
              const SizedBox(height: 12),

              // Division Dropdown with clear button
              _buildClearableDropdown<Divisions>(
                label: 'Select Division',
                selectedValue: _selectedDivision,
                items: Divisions.values,
                onChanged: (value) {
                  setState(() {
                    _selectedDivision = value;
                    _selectedDisTrict = null; // Reset district when division changes or clears
                  });
                },
              ),

              // District Dropdown with clear button
              _buildClearableDropdown<Districts>(
                label: _selectedDisTrict == null
                    ? (_selectedDivision == null ? 'Select District' : 'All')
                    : formatEnumValue(_selectedDisTrict!.name),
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

              // Specialty Dropdown with clear button
              _buildClearableDropdown<DoctorSpeciality>(
                label: 'Select Speciality',
                selectedValue: _selectedSpeciality,
                items: DoctorSpeciality.values,
                onChanged: (value) {
                  setState(() {
                    _selectedSpeciality = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Doctor Name Input
              TextField(
                controller: _doctorNameController,
                maxLength: 50,
                decoration: InputDecoration(
                  labelText: 'Doctor Name',
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Search Button
              ElevatedButton.icon(
                onPressed: () {
                  final filteredDoctors = getFilteredDoctors();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          FilteredDoctorsScreen(doctors: filteredDoctors),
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
