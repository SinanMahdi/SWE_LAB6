import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/widgets/async_list_view.dart';
import 'package:healthfinder/widgets/doctor_basic_info.dart';

class FilteredDoctorsScreen extends StatelessWidget {
  const FilteredDoctorsScreen({super.key, required this.query});
  final DirectoryQuery query;

  @override
  Widget build(BuildContext context) {
    final repository = AppScope.of(context).doctors;
    return Scaffold(
      appBar: AppBar(title: const Text('Available Doctors')),
      body: AsyncListView<Doctor>(
        load: () => repository.search(query),
        emptyMessage: 'No doctors found matching your filters.',
        countLabel: (n) => '$n doctor(s) found',
        itemBuilder: (context, doctor) => DoctorBasicInfo(
          name: doctor.name,
          degrees: doctor.degrees,
          speciality: doctor.speciality.name,
          contactinfo: doctor.contact,
          selectedDoctor: doctor,
        ),
      ),
    );
  }
}
