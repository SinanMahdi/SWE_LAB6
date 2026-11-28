import 'package:flutter/material.dart';
import 'package:healthfinder/models/hospital_model.dart';
import 'package:healthfinder/widgets/hospital_basic_info.dart';

class FilteredHospitalsScreen extends StatelessWidget {
  const FilteredHospitalsScreen({super.key, required this.hospitals});
  final List<Hospital> hospitals;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Hospitals'),
      ),
      body: hospitals.isEmpty
          ? const Center(
              child: Text(
                'No hospitals found based on your filters.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    '${hospitals.length} hospital(s) found',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: hospitals.length,
                    itemBuilder: (context, index) {
                      final hospital = hospitals[index];
                      return HospitalBasicInfo(
                        name: hospital.name,
                        address: hospital.address,
                        contactinfo: hospital.contact,
                        email: hospital.email ?? '',
                        website: hospital.website ?? '',
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
