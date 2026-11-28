import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/screens/booking_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';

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
class DoctorDetailsScreen extends StatefulWidget {
  const DoctorDetailsScreen({super.key, required this.doctor});
  final Doctor doctor;

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}


class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  Future<void> _launchDialer(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No contact number available')),
      );
      return;
    }
    var status = await Permission.phone.request();
    if (!mounted) return;

    if (status.isGranted) {
      final Uri uri = Uri.parse('tel:$phoneNumber');
      try {
        final canLaunch = await canLaunchUrl(uri);
        if (!mounted) return;
        if (canLaunch) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open dialer.')),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error occurred: ${e.toString()}')),
        );
      }
    } else if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Phone permission is required to make calls.')),
      );
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Phone permission permanently denied. Please enable it in settings.'),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: openAppSettings,
          ),
        ),
      );
    }
  }

  /// v1 only opened the phone dialer; v2 books a serial in the app.
  void _openBooking(Doctor doctor) {
    if (!AppScope.of(context).session.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to book an appointment.')),
      );
      return;
    }
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => BookingScreen(doctor: doctor)));
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final chamberDetails = doctor.chamberDetails.trim().isEmpty
        ? 'No chamber details available.'
        : doctor.chamberDetails;

    return Scaffold(
      appBar: AppBar(
        title: Text('Detailed Information',
            style: GoogleFonts.robotoSlab(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.blueAccent,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/Default_Image.jpg',
                height: 240,
                width: 240,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              doctor.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.robotoSlab(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
                shadows: const [
                  Shadow(
                      color: Colors.black26,
                      offset: Offset(1, 1),
                      blurRadius: 3),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              formatEnumValue(doctor.speciality.name),
              textAlign: TextAlign.center,
              style: GoogleFonts.openSans(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.blueGrey[600],
                letterSpacing: 0.4,
                shadows: [],
              ),
            ),
            const SizedBox(height: 14),
            const SizedBox(height: 14),
            Text(
              doctor.degrees,
              textAlign: TextAlign.center,
              style: GoogleFonts.openSans(
                fontSize: 20,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
                height: 1.4,
                shadows: const [
                  Shadow(
                      color: Colors.black12,
                      offset: Offset(1, 1),
                      blurRadius: 2),
                ],
              ),
            ),
            const SizedBox(height: 36),
            Text(
              'Chamber Details',
              textAlign: TextAlign.center,
              style: GoogleFonts.robotoSlab(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                color: Colors.black87,
                shadows: const [
                  Shadow(
                      color: Colors.black26,
                      offset: Offset(1, 1),
                      blurRadius: 3),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Text(
                chamberDetails,
                textAlign: TextAlign.left,
                style: GoogleFonts.openSans(
                  fontSize: 16,
                  height: 1.6,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 44),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.event_available),
                label: Text(
                  'Book an Appointment',
                  style: GoogleFonts.openSans(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: () => _openBooking(doctor),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.phone),
                label: const Text('Call the chamber'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await _launchDialer(doctor.contact);
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
