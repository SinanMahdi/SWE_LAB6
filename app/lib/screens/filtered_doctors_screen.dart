import 'package:flutter/material.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/widgets/doctor_basic_info.dart';

class FilteredDoctorsScreen extends StatelessWidget {
  const FilteredDoctorsScreen({super.key, required this.doctors});
  final List<Doctor> doctors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Doctors'),
      ),
      body: doctors.isEmpty
          ? Center(
              child: Text(
                'No doctors found matching your filters.',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    '${doctors.length} doctor(s) found',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: doctors.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doctor = doctors[index];
                      return DoctorBasicInfo(
                        name: doctor.name,
                        degrees: doctor.degrees,
                        speciality: doctor.speciality.name,
                        contactinfo: doctor.contact,
                        selectedDoctor: doctor,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
