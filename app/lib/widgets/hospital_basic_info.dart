import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HospitalBasicInfo extends StatelessWidget {
  const HospitalBasicInfo({
    super.key,
    required this.name,
    required this.address,
    required this.contactinfo,
    required this.email,
    required this.website,
  });

  final String name;
  final String address;
  final String contactinfo;
  final String email;
  final String website;

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Error launching $url: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tap to interact',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {}, // Add onTap if you want
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                const SizedBox(height: 8),
                Text(
                  address,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.blueAccent),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () async {
                        await _launchUrl('tel:$contactinfo');
                      },
                      child: Text(
                        contactinfo,
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.email, size: 16, color: Colors.blueAccent),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () async {
                        await _launchUrl('mailto:$email');
                      },
                      child: Text(
                        email,
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.language, size: 16, color: Colors.blueAccent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: GestureDetector(
                        onTap: () async {
                          var url = website.startsWith('http')
                              ? website
                              : 'http://$website';
                          await _launchUrl(url);
                        },
                        child: Text(
                          website,
                          style: TextStyle(
                            color: Colors.blue[800],
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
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
