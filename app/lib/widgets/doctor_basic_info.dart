import 'package:flutter/material.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/screens/doctor_details_screen.dart';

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

class DoctorBasicInfo extends StatelessWidget {
  const DoctorBasicInfo({
    super.key,
    required this.name,
    required this.degrees,
    required this.speciality,
    required this.contactinfo,
    required this.selectedDoctor,
  });

  final String name;
  final String degrees;
  final String speciality;
  final String contactinfo;
  final Doctor selectedDoctor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tap to view detailed info',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DoctorDetailsScreen(doctor: selectedDoctor),
            ),
          );
        },
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: const Color.fromARGB(255, 226, 234, 246),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  degrees,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Speciality: ${formatEnumValue(speciality)}',
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.blueAccent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        contactinfo,
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
