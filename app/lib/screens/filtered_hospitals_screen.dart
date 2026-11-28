import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/hospital_model.dart';
import 'package:healthfinder/widgets/async_list_view.dart';
import 'package:healthfinder/widgets/hospital_basic_info.dart';

class FilteredHospitalsScreen extends StatelessWidget {
  const FilteredHospitalsScreen({super.key, required this.query});
  final DirectoryQuery query;

  @override
  Widget build(BuildContext context) {
    final repository = AppScope.of(context).hospitals;
    return Scaffold(
      appBar: AppBar(title: const Text('Available Hospitals')),
      body: AsyncListView<Hospital>(
        load: () => repository.search(query),
        emptyMessage: 'No hospitals found based on your filters.',
        countLabel: (n) => '$n hospital(s) found',
        itemBuilder: (context, hospital) => HospitalBasicInfo(
          name: hospital.name,
          address: hospital.address,
          contactinfo: hospital.contact,
          email: hospital.email ?? '',
          website: hospital.website ?? '',
        ),
      ),
    );
  }
}
