import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';

const List<Doctor> sampleDoctors = [
  // Barisal Division
  Doctor(
    id: 'B001',
    name: 'Dr. Jamal Uddin',
    division: Divisions.barisal,
    district: Districts.barguna,
    speciality: DoctorSpeciality.general_physician,
    contact: '01950000001',
    degrees: 'MBBS',
    chamberDetails: '''
Barisal General Hospital
Sadar Road, Barguna
Appointment Number: 01950000001

Saturday: 9 AM – 1 PM
Sunday: 9 AM – 1 PM
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'B002',
    name: 'Dr. Nusrat Jahan',
    division: Divisions.barisal,
    district: Districts.barisal,
    speciality: DoctorSpeciality.gynecologist,
    contact: '01950000002',
    degrees: 'MBBS, FCPS (Obs & Gynae)',
    chamberDetails: '''
Barisal Women Clinic
Khalishpur, Barisal
Appointment Number: 01950000002

Saturday: 10 AM – 3 PM
Sunday: Closed
Monday: 10 AM – 3 PM
Tuesday: 10 AM – 3 PM
Wednesday: 10 AM – 3 PM
Thursday: 10 AM – 3 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'B003',
    name: 'Dr. Farhana Begum',
    division: Divisions.barisal,
    district: Districts.bhola,
    speciality: DoctorSpeciality.dermatologist,
    contact: '01950000003',
    degrees: 'MBBS, MD (Dermatology)',
    chamberDetails: '''
Bhola Skin Center
Main Road, Bhola
Appointment Number: 01950000003

Saturday: 4 PM – 8 PM
Sunday: Closed
Monday: 4 PM – 8 PM
Tuesday: 4 PM – 8 PM
Wednesday: 4 PM – 8 PM
Thursday: 4 PM – 8 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'B004',
    name: 'Dr. Kamal Hossain',
    division: Divisions.barisal,
    district: Districts.jhalokathi,
    speciality: DoctorSpeciality.cardiologist,
    contact: '01950000004',
    degrees: 'MBBS, FCPS (Cardiology)',
    chamberDetails: '''
Jhalokathi Heart Care
Hospital Road, Jhalokathi
Appointment Number: 01950000004

Saturday: 5 PM – 9 PM
Sunday: 5 PM – 9 PM
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
  ),
    Doctor(
    id: 'B005',
    name: 'Dr. Salma Akter',
    division: Divisions.barisal,
    district: Districts.patuakhali,
    speciality: DoctorSpeciality.pediatrician,
    contact: '01950000005',
    degrees: 'MBBS, FCPS (Pediatrics)',
    chamberDetails: '''
Patuakhali Children’s Hospital
Kazi Road, Patuakhali
Appointment Number: 01950000005

Saturday: 9 AM – 12 PM
Sunday: Closed
Monday: 9 AM – 12 PM
Tuesday: 9 AM – 12 PM
Wednesday: 9 AM – 12 PM
Thursday: 9 AM – 12 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'B006',
    name: 'Dr. Rafiq Islam',
    division: Divisions.barisal,
    district: Districts.pirojpur,
    speciality: DoctorSpeciality.orthopedic_surgeon,
    contact: '01950000006',
    degrees: 'MBBS, MS (Orthopedics)',
    chamberDetails: '''
Pirojpur Orthopedic Center
Hospital Lane, Pirojpur
Appointment Number: 01950000006

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
  ),
  // Chattogram Division
  Doctor(
    id: 'C001',
    name: 'Dr. Kamal Hossain',
    division: Divisions.chattogram,
    district: Districts.bandarban,
    speciality: DoctorSpeciality.gastroenterologist,
    contact: '01820000001',
    degrees: 'MBBS, MD (Gastroenterology)',
    chamberDetails: '''
Medinova Hospital, Bandarban
Main Road, Bandarban
Appointment Number: 01820000001

Saturday: 3 PM – 9 PM
Sunday: 3 PM – 9 PM
Monday: 3 PM – 9 PM
Tuesday: 3 PM – 9 PM
Wednesday: 3 PM – 9 PM
Thursday: 3 PM – 9 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C002',
    name: 'Dr. Nusrat Jahan',
    division: Divisions.chattogram,
    district: Districts.brahmanbaria,
    speciality: DoctorSpeciality.pediatrician,
    contact: '01820000002',
    degrees: 'MBBS, FCPS (Pediatrics)',
    chamberDetails: '''
Max Hospital, Brahmanbaria
Appointment Number: 01820000002

Saturday: 10 AM – 1 PM
Sunday: Closed
Monday: 10 AM – 1 PM
Tuesday: 10 AM – 1 PM
Wednesday: 10 AM – 1 PM
Thursday: 10 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C003',
    name: 'Dr. Farida Akter',
    division: Divisions.chattogram,
    district: Districts.chandpur,
    speciality: DoctorSpeciality.dermatologist,
    contact: '01820000003',
    degrees: 'MBBS, MD (Dermatology)',
    chamberDetails: '''
Chandpur Skin Care
Hospital Road, Chandpur
Appointment Number: 01820000003

Saturday: 4 PM – 8 PM
Sunday: Closed
Monday: 4 PM – 8 PM
Tuesday: 4 PM – 8 PM
Wednesday: 4 PM – 8 PM
Thursday: 4 PM – 8 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C004',
    name: 'Dr. Hasan Mahmud',
    division: Divisions.chattogram,
    district: Districts.chattogram,
    speciality: DoctorSpeciality.orthopedic_surgeon,
    contact: '01820000004',
    degrees: 'MBBS, MS (Orthopedics)',
    chamberDetails: '''
Chattogram Orthopedic Center
Mehedibag, Chattogram City
Appointment Number: 01820000004

Saturday: 4 PM – 7 PM
Sunday: Closed
Monday: 4 PM – 7 PM
Tuesday: 4 PM – 7 PM
Wednesday: 4 PM – 7 PM
Thursday: 4 PM – 7 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C005',
    name: 'Dr. Jamal Uddin',
    division: Divisions.chattogram,
    district: Districts.coxs_bazar,
    speciality: DoctorSpeciality.pulmonologist,
    contact: '01820000005',
    degrees: 'MBBS, MD (Pulmonology)',
    chamberDetails: '''
Cox's Bazar Lung Clinic
Main Road, Cox's Bazar
Appointment Number: 01820000005

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C006',
    name: 'Dr. Fatima Begum',
    division: Divisions.chattogram,
    district: Districts.feni,
    speciality: DoctorSpeciality.radiologist,
    contact: '01820000006',
    degrees: 'MBBS, MD (Radiology)',
    chamberDetails: '''
Feni Diagnostic Center
Hospital Road, Feni
Appointment Number: 01820000006

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C007',
    name: 'Dr. Anwar Hossain',
    division: Divisions.chattogram,
    district: Districts.khagrachari,
    speciality: DoctorSpeciality.neurologist,
    contact: '01820000007',
    degrees: 'MBBS, MD (Neurology)',
    chamberDetails: '''
Khagrachari Medical Center
Main Road, Khagrachari
Appointment Number: 01820000007

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C008',
    name: 'Dr. Salma Akhter',
    division: Divisions.chattogram,
    district: Districts.lakshmipur,
    speciality: DoctorSpeciality.obstetrician,
    contact: '01820000008',
    degrees: 'MBBS, FCPS (Obs & Gynae)',
    chamberDetails: '''
Lakshmipur Women’s Hospital
Hospital Road, Lakshmipur
Appointment Number: 01820000008

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C009',
    name: 'Dr. Khaled Hasan',
    division: Divisions.chattogram,
    district: Districts.noakhali,
    speciality: DoctorSpeciality.cardiologist,
    contact: '01820000009',
    degrees: 'MBBS, FCPS (Cardiology)',
    chamberDetails: '''
Noakhali Heart Care Center
Main Road, Noakhali
Appointment Number: 01820000009

Saturday: 5 PM – 9 PM
Sunday: 5 PM – 9 PM
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'C010',
    name: 'Dr. Fatema Khatun',
    division: Divisions.chattogram,
    district: Districts.rangamati,
    speciality: DoctorSpeciality.nephrologist,
    contact: '01820000010',
    degrees: 'MBBS, MD (Nephrology)',
    chamberDetails: '''
Rangamati Kidney Care
Hilltop Road, Rangamati
Appointment Number: 01820000010

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
  ),
  // Dhaka Division
  Doctor(
    id: 'D001',
    name: 'Dr. Ayesha Rahman',
    division: Divisions.dhaka,
    district: Districts.dhaka,
    speciality: DoctorSpeciality.cardiologist,
    contact: '01710000001',
    degrees: 'MBBS, FCPS (Cardiology)',
    chamberDetails: '''
Popular Diagnostic Center, Dhanmondi
House 16, Road 2, Dhanmondi, Dhaka
Appointment Number: 09613787801

Saturday: 5 PM – 9 PM
Sunday: 5 PM – 9 PM
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D002',
    name: 'Dr. Tanvir Hasan',
    division: Divisions.dhaka,
    district: Districts.narayanganj,
    speciality: DoctorSpeciality.dermatologist,
    contact: '01710000002',
    degrees: 'MBBS, MD (Dermatology)',
    chamberDetails: '''
Narayanganj Skin Clinic
Chashara, Narayanganj
Appointment Number: 01711000002

Saturday: 4 PM – 8 PM
Sunday: Closed
Monday: 4 PM – 8 PM
Tuesday: 4 PM – 8 PM
Wednesday: 4 PM – 8 PM
Thursday: 4 PM – 8 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D003',
    name: 'Dr. Rina Chowdhury',
    division: Divisions.dhaka,
    district: Districts.faridpur,
    speciality: DoctorSpeciality.psychiatrist,
    contact: '01710000003',
    degrees: 'MBBS, MD (Psychiatry)',
    chamberDetails: '''
Faridpur Mental Health Center
Hospital Road, Faridpur
Appointment Number: 01710000003

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D004',
    name: 'Dr. Samiul Islam',
    division: Divisions.dhaka,
    district: Districts.gazipur,
    speciality: DoctorSpeciality.neurologist,
    contact: '01710000004',
    degrees: 'MBBS, MD (Neurology)',
    chamberDetails: '''
Gazipur Neurology Clinic
Main Road, Gazipur
Appointment Number: 01710000004

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D005',
    name: 'Dr. Farida Khatun',
    division: Divisions.dhaka,
    district: Districts.gopalganj,
    speciality: DoctorSpeciality.obstetrician,
    contact: '01710000005',
    degrees: 'MBBS, FCPS (Obs & Gynae)',
    chamberDetails: '''
Gopalganj Women’s Hospital
Hospital Road, Gopalganj
Appointment Number: 01710000005

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D006',
    name: 'Dr. Kamal Hossain',
    division: Divisions.dhaka,
    district: Districts.kishoreganj,
    speciality: DoctorSpeciality.general_surgeon,
    contact: '01710000006',
    degrees: 'MBBS, MS (Surgery)',
    chamberDetails: '''
Kishoreganj General Hospital
Main Street, Kishoreganj
Appointment Number: 01710000006

Saturday: 10 AM – 4 PM
Sunday: Closed
Monday: 10 AM – 4 PM
Tuesday: 10 AM – 4 PM
Wednesday: 10 AM – 4 PM
Thursday: 10 AM – 4 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D007',
    name: 'Dr. Anika Sultana',
    division: Divisions.dhaka,
    district: Districts.madaripur,
    speciality: DoctorSpeciality.radiologist,
    contact: '01710000007',
    degrees: 'MBBS, MD (Radiology)',
    chamberDetails: '''
Madaripur Diagnostic Center
Hospital Lane, Madaripur
Appointment Number: 01710000007

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D008',
    name: 'Dr. Sahidul Islam',
    division: Divisions.dhaka,
    district: Districts.manikganj,
    speciality: DoctorSpeciality.pediatrician,
    contact: '01710000008',
    degrees: 'MBBS, FCPS (Pediatrics)',
    chamberDetails: '''
Manikganj Children’s Hospital
Main Road, Manikganj
Appointment Number: 01710000008

Saturday: 10 AM – 1 PM
Sunday: Closed
Monday: 10 AM – 1 PM
Tuesday: 10 AM – 1 PM
Wednesday: 10 AM – 1 PM
Thursday: 10 AM – 1 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D009',
    name: 'Dr. Taslima Begum',
    division: Divisions.dhaka,
    district: Districts.munshiganj,
    speciality: DoctorSpeciality.general_physician,
    contact: '01710000009',
    degrees: 'MBBS',
    chamberDetails: '''
Munshiganj General Clinic
Station Road, Munshiganj
Appointment Number: 01710000009

Saturday: 9 AM – 2 PM
Sunday: Closed
Monday: 9 AM – 2 PM
Tuesday: 9 AM – 2 PM
Wednesday: 9 AM – 2 PM
Thursday: 9 AM – 2 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D010',
    name: 'Dr. Rafiq Ahmed',
    division: Divisions.dhaka,
    district: Districts.narsingdi,
    speciality: DoctorSpeciality.infectious_disease_specialist,
    contact: '01710000010',
    degrees: 'MBBS, MD (Infectious Disease)',
    chamberDetails: '''
Narsingdi Infectious Disease Center
Hospital Road, Narsingdi
Appointment Number: 01710000010

Saturday: 4 PM – 7 PM
Sunday: Closed
Monday: 4 PM – 7 PM
Tuesday: 4 PM – 7 PM
Wednesday: 4 PM – 7 PM
Thursday: 4 PM – 7 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D011',
    name: 'Dr. Jahanara Khatun',
    division: Divisions.dhaka,
    district: Districts.rajbari,
    speciality: DoctorSpeciality.endocrinologist,
    contact: '01710000011',
    degrees: 'MBBS, MD (Endocrinology)',
    chamberDetails: '''
Rajbari Endocrinology Clinic
Main Road, Rajbari
Appointment Number: 01710000011

Saturday: 9 AM – 12 PM
Sunday: Closed
Monday: 9 AM – 12 PM
Tuesday: 9 AM – 12 PM
Wednesday: 9 AM – 12 PM
Thursday: 9 AM – 12 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D012',
    name: 'Dr. Salma Begum',
    division: Divisions.dhaka,
    district: Districts.shariatpur,
    speciality: DoctorSpeciality.general_surgeon,
    contact: '01710000012',
    degrees: 'MBBS, MS (Surgery)',
    chamberDetails: '''
Shariatpur General Hospital
Hospital Road, Shariatpur
Appointment Number: 01710000012

Saturday: 10 AM – 3 PM
Sunday: Closed
Monday: 10 AM – 3 PM
Tuesday: 10 AM – 3 PM
Wednesday: 10 AM – 3 PM
Thursday: 10 AM – 3 PM
Friday: Closed
''',
  ),
  Doctor(
    id: 'D013',
    name: 'Dr. Kazi Imran',
    division: Divisions.dhaka,
    district: Districts.tangail,
    speciality: DoctorSpeciality.nephrologist,
    contact: '01710000013',
    degrees: 'MBBS, MD (Nephrology)',
    chamberDetails: '''
Tangail Kidney Care Center
Main Road, Tangail
Appointment Number: 01710000013

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
  ),
  // Khulna Division
Doctor(
  id: 'K001',
  name: 'Dr. Farhana Islam',
  division: Divisions.khulna,
  district: Districts.khulna,
  speciality: DoctorSpeciality.orthopedic_surgeon,
  contact: '01740000001',
  degrees: 'MBBS, MS (Orthopedics)',
  chamberDetails: '''
Khulna City Hospital
Boyra, Khulna
Appointment Number: 01740000001

Saturday: 4 PM – 8 PM
Sunday: Closed
Monday: 4 PM – 8 PM
Tuesday: 4 PM – 8 PM
Wednesday: 4 PM – 8 PM
Thursday: 4 PM – 8 PM
Friday: Closed
''',
),
Doctor(
  id: 'K002',
  name: 'Dr. Raihan Ahmed',
  division: Divisions.khulna,
  district: Districts.jessore,
  speciality: DoctorSpeciality.psychiatrist,
  contact: '01740000002',
  degrees: 'MBBS, MD (Psychiatry)',
  chamberDetails: '''
Mental Health Centre, Jessore
New Market, Jessore
Appointment Number: 01740000002

Saturday: Closed
Sunday: 2 PM – 6 PM
Monday: 2 PM – 6 PM
Tuesday: 2 PM – 6 PM
Wednesday: 2 PM – 6 PM
Thursday: Closed
Friday: Closed
''',
),
Doctor(
  id: 'K003',
  name: 'Dr. Sabrina Begum',
  division: Divisions.khulna,
  district: Districts.bagerhat,
  speciality: DoctorSpeciality.gastroenterologist,
  contact: '01740000003',
  degrees: 'MBBS, MD (Gastroenterology)',
  chamberDetails: '''
Bagerhat Medical Clinic
Main Road, Bagerhat
Appointment Number: 01740000003

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'K004',
  name: 'Dr. Asif Rahman',
  division: Divisions.khulna,
  district: Districts.chuadanga,
  speciality: DoctorSpeciality.cardiologist,
  contact: '01740000004',
  degrees: 'MBBS, FCPS (Cardiology)',
  chamberDetails: '''
Chuadanga Heart Care Center
Hospital Road, Chuadanga
Appointment Number: 01740000004

Saturday: 5 PM – 9 PM
Sunday: Closed
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
),
Doctor(
  id: 'K005',
  name: 'Dr. Laila Ahmed',
  division: Divisions.khulna,
  district: Districts.jhenaidah,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01740000005',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Jhenaidah Skin Clinic
Main Street, Jhenaidah
Appointment Number: 01740000005

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'K006',
  name: 'Dr. Tania Rahman',
  division: Divisions.khulna,
  district: Districts.kushtia,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01740000006',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Kushtia Children’s Hospital
Hospital Lane, Kushtia
Appointment Number: 01740000006

Saturday: 9 AM – 12 PM
Sunday: Closed
Monday: 9 AM – 12 PM
Tuesday: 9 AM – 12 PM
Wednesday: 9 AM – 12 PM
Thursday: 9 AM – 12 PM
Friday: Closed
''',
),
Doctor(
  id: 'K007',
  name: 'Dr. Nurul Islam',
  division: Divisions.khulna,
  district: Districts.magura,
  speciality: DoctorSpeciality.general_physician,
  contact: '01740000007',
  degrees: 'MBBS',
  chamberDetails: '''
Magura General Clinic
Main Street, Magura
Appointment Number: 01740000007

Saturday: 8 AM – 2 PM
Sunday: Closed
Monday: 8 AM – 2 PM
Tuesday: 8 AM – 2 PM
Wednesday: 8 AM – 2 PM
Thursday: 8 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'K008',
  name: 'Dr. Sumaiya Akter',
  division: Divisions.khulna,
  district: Districts.meherpur,
  speciality: DoctorSpeciality.endocrinologist,
  contact: '01740000008',
  degrees: 'MBBS, MD (Endocrinology)',
  chamberDetails: '''
Meherpur Endocrinology Center
Hospital Road, Meherpur
Appointment Number: 01740000008

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'K009',
  name: 'Dr. Rashid Ahmed',
  division: Divisions.khulna,
  district: Districts.narail,
  speciality: DoctorSpeciality.neurologist,
  contact: '01740000009',
  degrees: 'MBBS, MD (Neurology)',
  chamberDetails: '''
Narail Neurology Clinic
Main Road, Narail
Appointment Number: 01740000009

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'K010',
  name: 'Dr. Nazma Begum',
  division: Divisions.khulna,
  district: Districts.satkhira,
  speciality: DoctorSpeciality.oncologist,
  contact: '01740000010',
  degrees: 'MBBS, MD (Oncology)',
  chamberDetails: '''
Satkhira Cancer Center
Hospital Road, Satkhira
Appointment Number: 01740000010

Saturday: 10 AM – 4 PM
Sunday: Closed
Monday: 10 AM – 4 PM
Tuesday: 10 AM – 4 PM
Wednesday: 10 AM – 4 PM
Thursday: 10 AM – 4 PM
Friday: Closed
''',
),
// Barisal Division
Doctor(
  id: 'B001',
  name: 'Dr. Jamal Uddin',
  division: Divisions.barisal,
  district: Districts.barisal,
  speciality: DoctorSpeciality.general_physician,
  contact: '01950000001',
  degrees: 'MBBS',
  chamberDetails: '''
Barisal General Hospital
Sadar Road, Barisal
Appointment Number: 01950000001

Saturday: 9 AM – 1 PM
Sunday: 9 AM – 1 PM
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'B002',
  name: 'Dr. Salma Akter',
  division: Divisions.barisal,
  district: Districts.barguna,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01950000002',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Barguna Children’s Clinic
Main Road, Barguna
Appointment Number: 01950000002

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'B003',
  name: 'Dr. Farida Begum',
  division: Divisions.barisal,
  district: Districts.bhola,
  speciality: DoctorSpeciality.obstetrician,
  contact: '01950000003',
  degrees: 'MBBS, FCPS (Obs & Gynae)',
  chamberDetails: '''
Bhola Women’s Health Center
Hospital Road, Bhola
Appointment Number: 01950000003

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'B004',
  name: 'Dr. Rashid Ahmed',
  division: Divisions.barisal,
  district: Districts.jhalokathi,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01950000004',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Jhalokathi Skin Clinic
Main Street, Jhalokathi
Appointment Number: 01950000004

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'B005',
  name: 'Dr. Kamal Hossain',
  division: Divisions.barisal,
  district: Districts.patuakhali,
  speciality: DoctorSpeciality.general_surgeon,
  contact: '01950000005',
  degrees: 'MBBS, MS (Surgery)',
  chamberDetails: '''
Patuakhali General Hospital
Hospital Road, Patuakhali
Appointment Number: 01950000005

Saturday: 9 AM – 12 PM
Sunday: Closed
Monday: 9 AM – 12 PM
Tuesday: 9 AM – 12 PM
Wednesday: 9 AM – 12 PM
Thursday: 9 AM – 12 PM
Friday: Closed
''',
),
Doctor(
  id: 'B006',
  name: 'Dr. Laila Chowdhury',
  division: Divisions.barisal,
  district: Districts.pirojpur,
  speciality: DoctorSpeciality.radiologist,
  contact: '01950000006',
  degrees: 'MBBS, MD (Radiology)',
  chamberDetails: '''
Pirojpur Diagnostic Center
Main Road, Pirojpur
Appointment Number: 01950000006

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
// Mymensingh Division
Doctor(
  id: 'M001',
  name: 'Dr. Jamal Uddin',
  division: Divisions.mymensingh,
  district: Districts.jamalpur,
  speciality: DoctorSpeciality.general_physician,
  contact: '01890000001',
  degrees: 'MBBS',
  chamberDetails: '''
Jamalpur General Clinic
Main Road, Jamalpur
Appointment Number: 01890000001

Saturday: 9 AM – 1 PM
Sunday: 9 AM – 1 PM
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'M002',
  name: 'Dr. Farida Begum',
  division: Divisions.mymensingh,
  district: Districts.mymensingh,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01890000002',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Mymensingh Children’s Hospital
Hospital Road, Mymensingh
Appointment Number: 01890000002

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'M003',
  name: 'Dr. Kamal Hossain',
  division: Divisions.mymensingh,
  district: Districts.netrokona,
  speciality: DoctorSpeciality.neurologist,
  contact: '01890000003',
  degrees: 'MBBS, MD (Neurology)',
  chamberDetails: '''
Netrokona Neurology Clinic
Main Street, Netrokona
Appointment Number: 01890000003

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
),
Doctor(
  id: 'M004',
  name: 'Dr. Laila Ahmed',
  division: Divisions.mymensingh,
  district: Districts.sherpur,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01890000004',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Sherpur Skin Clinic
Hospital Road, Sherpur
Appointment Number: 01890000004

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
// Rajshahi Division
Doctor(
  id: 'R003',
  name: 'Dr. Shafiqur Rahman',
  division: Divisions.rajshahi,
  district: Districts.naogaon,
  speciality: DoctorSpeciality.neurologist,
  contact: '01630000001',
  degrees: 'MBBS, MD (Neurology)',
  chamberDetails: '''
Naogaon Medical Center
Main Road, Naogaon
Appointment Number: 01630000001

Saturday: 5 PM – 8 PM
Sunday: Closed
Monday: 5 PM – 8 PM
Tuesday: 5 PM – 8 PM
Wednesday: 5 PM – 8 PM
Thursday: 5 PM – 8 PM
Friday: Closed
''',
),
Doctor(
  id: 'R004',
  name: 'Dr. Anika Sultana',
  division: Divisions.rajshahi,
  district: Districts.bogura,
  speciality: DoctorSpeciality.obstetrician,
  contact: '01630000002',
  degrees: 'MBBS, FCPS (Obs & Gynae)',
  chamberDetails: '''
Shapla Clinic, Bogura
Station Road, Bogura
Appointment Number: 01630000002

Saturday: 3 PM – 6 PM
Sunday: 3 PM – 6 PM
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'R005',
  name: 'Dr. Saiful Islam',
  division: Divisions.rajshahi,
  district: Districts.chapainawabganj,
  speciality: DoctorSpeciality.cardiologist,
  contact: '01630000003',
  degrees: 'MBBS, FCPS (Cardiology)',
  chamberDetails: '''
Chapainawabganj Cardiac Care
Main Street, Chapainawabganj
Appointment Number: 01630000003

Saturday: 5 PM – 9 PM
Sunday: Closed
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
),
Doctor(
  id: 'R006',
  name: 'Dr. Nabila Khan',
  division: Divisions.rajshahi,
  district: Districts.joypurhat,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01630000004',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Joypurhat Skin Clinic
Hospital Road, Joypurhat
Appointment Number: 01630000004

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'R007',
  name: 'Dr. Farhana Ahmed',
  division: Divisions.rajshahi,
  district: Districts.natore,
  speciality: DoctorSpeciality.general_physician,
  contact: '01630000005',
  degrees: 'MBBS',
  chamberDetails: '''
Natore General Clinic
Main Road, Natore
Appointment Number: 01630000005

Saturday: 8 AM – 2 PM
Sunday: Closed
Monday: 8 AM – 2 PM
Tuesday: 8 AM – 2 PM
Wednesday: 8 AM – 2 PM
Thursday: 8 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'R008',
  name: 'Dr. Khalid Rahman',
  division: Divisions.rajshahi,
  district: Districts.pabna,
  speciality: DoctorSpeciality.neurologist,
  contact: '01630000006',
  degrees: 'MBBS, MD (Neurology)',
  chamberDetails: '''
Pabna Neurology Center
Hospital Road, Pabna
Appointment Number: 01630000006

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
),
Doctor(
  id: 'R009',
  name: 'Dr. Nuzhat Sultana',
  division: Divisions.rajshahi,
  district: Districts.rajshahi,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01630000007',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Rajshahi Children’s Hospital
Hospital Road, Rajshahi
Appointment Number: 01630000007

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'R010',
  name: 'Dr. Tamanna Islam',
  division: Divisions.rajshahi,
  district: Districts.sirajganj,
  speciality: DoctorSpeciality.orthopedic_surgeon,
  contact: '01630000008',
  degrees: 'MBBS, MS (Orthopedics)',
  chamberDetails: '''
Sirajganj Orthopedic Clinic
Main Road, Sirajganj
Appointment Number: 01630000008

Saturday: 4 PM – 8 PM
Sunday: Closed
Monday: 4 PM – 8 PM
Tuesday: 4 PM – 8 PM
Wednesday: 4 PM – 8 PM
Thursday: 4 PM – 8 PM
Friday: Closed
''',
),
// Rangpur Division
Doctor(
  id: 'RG001',
  name: 'Dr. Hasan Mahmud',
  division: Divisions.rangpur,
  district: Districts.dinajpur,
  speciality: DoctorSpeciality.general_physician,
  contact: '01980000001',
  degrees: 'MBBS',
  chamberDetails: '''
Dinajpur General Clinic
Main Road, Dinajpur
Appointment Number: 01980000001

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG002',
  name: 'Dr. Sharmin Akter',
  division: Divisions.rangpur,
  district: Districts.gaibandha,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01980000002',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Gaibandha Children’s Hospital
Hospital Road, Gaibandha
Appointment Number: 01980000002

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG003',
  name: 'Dr. Asif Rahman',
  division: Divisions.rangpur,
  district: Districts.kurigram,
  speciality: DoctorSpeciality.neurologist,
  contact: '01980000003',
  degrees: 'MBBS, MD (Neurology)',
  chamberDetails: '''
Kurigram Neurology Center
Main Street, Kurigram
Appointment Number: 01980000003

Saturday: 3 PM – 7 PM
Sunday: Closed
Monday: 3 PM – 7 PM
Tuesday: 3 PM – 7 PM
Wednesday: 3 PM – 7 PM
Thursday: 3 PM – 7 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG004',
  name: 'Dr. Tasnim Sultana',
  division: Divisions.rangpur,
  district: Districts.lalmonirhat,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01980000004',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Lalmonirhat Skin Clinic
Hospital Road, Lalmonirhat
Appointment Number: 01980000004

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG005',
  name: 'Dr. Kamal Hossain',
  division: Divisions.rangpur,
  district: Districts.nilphamari,
  speciality: DoctorSpeciality.cardiologist,
  contact: '01980000005',
  degrees: 'MBBS, FCPS (Cardiology)',
  chamberDetails: '''
Nilphamari Cardiac Center
Main Road, Nilphamari
Appointment Number: 01980000005

Saturday: 5 PM – 9 PM
Sunday: Closed
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG006',
  name: 'Dr. Nabila Rahman',
  division: Divisions.rangpur,
  district: Districts.panchagarh,
  speciality: DoctorSpeciality.psychiatrist,
  contact: '01980000006',
  degrees: 'MBBS, MD (Psychiatry)',
  chamberDetails: '''
Panchagarh Mental Health Centre
Hospital Road, Panchagarh
Appointment Number: 01980000006

Saturday: Closed
Sunday: 2 PM – 6 PM
Monday: 2 PM – 6 PM
Tuesday: 2 PM – 6 PM
Wednesday: 2 PM – 6 PM
Thursday: Closed
Friday: Closed
''',
),
Doctor(
  id: 'RG007',
  name: 'Dr. Farhana Akter',
  division: Divisions.rangpur,
  district: Districts.rangpur,
  speciality: DoctorSpeciality.general_surgeon,
  contact: '01980000007',
  degrees: 'MBBS, MS (Surgery)',
  chamberDetails: '''
Rangpur General Hospital
Main Street, Rangpur
Appointment Number: 01980000007

Saturday: 8 AM – 2 PM
Sunday: Closed
Monday: 8 AM – 2 PM
Tuesday: 8 AM – 2 PM
Wednesday: 8 AM – 2 PM
Thursday: 8 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'RG008',
  name: 'Dr. Sumaiya Islam',
  division: Divisions.rangpur,
  district: Districts.thakurgaon,
  speciality: DoctorSpeciality.endocrinologist,
  contact: '01980000008',
  degrees: 'MBBS, MD (Endocrinology)',
  chamberDetails: '''
Thakurgaon Endocrinology Center
Hospital Road, Thakurgaon
Appointment Number: 01980000008

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
// Sylhet Division
Doctor(
  id: 'S001',
  name: 'Dr. Anwar Hossain',
  division: Divisions.sylhet,
  district: Districts.habiganj,
  speciality: DoctorSpeciality.general_physician,
  contact: '01990000001',
  degrees: 'MBBS',
  chamberDetails: '''
Habiganj General Clinic
Main Road, Habiganj
Appointment Number: 01990000001

Saturday: 9 AM – 1 PM
Sunday: Closed
Monday: 9 AM – 1 PM
Tuesday: 9 AM – 1 PM
Wednesday: 9 AM – 1 PM
Thursday: 9 AM – 1 PM
Friday: Closed
''',
),
Doctor(
  id: 'S002',
  name: 'Dr. Nusrat Jahan',
  division: Divisions.sylhet,
  district: Districts.moulvibazar,
  speciality: DoctorSpeciality.pediatrician,
  contact: '01990000002',
  degrees: 'MBBS, FCPS (Pediatrics)',
  chamberDetails: '''
Moulvibazar Children’s Hospital
Hospital Road, Moulvibazar
Appointment Number: 01990000002

Saturday: 10 AM – 2 PM
Sunday: Closed
Monday: 10 AM – 2 PM
Tuesday: 10 AM – 2 PM
Wednesday: 10 AM – 2 PM
Thursday: 10 AM – 2 PM
Friday: Closed
''',
),
Doctor(
  id: 'S003',
  name: 'Dr. Farzana Akter',
  division: Divisions.sylhet,
  district: Districts.sunamganj,
  speciality: DoctorSpeciality.dermatologist,
  contact: '01990000003',
  degrees: 'MBBS, MD (Dermatology)',
  chamberDetails: '''
Sunamganj Skin Clinic
Hospital Road, Sunamganj
Appointment Number: 01990000003

Saturday: 3 PM – 6 PM
Sunday: Closed
Monday: 3 PM – 6 PM
Tuesday: 3 PM – 6 PM
Wednesday: 3 PM – 6 PM
Thursday: 3 PM – 6 PM
Friday: Closed
''',
),
Doctor(
  id: 'S004',
  name: 'Dr. Kamal Uddin',
  division: Divisions.sylhet,
  district: Districts.sylhet,
  speciality: DoctorSpeciality.cardiologist,
  contact: '01990000004',
  degrees: 'MBBS, FCPS (Cardiology)',
  chamberDetails: '''
Sylhet Cardiac Care
Main Road, Sylhet
Appointment Number: 01990000004

Saturday: 5 PM – 9 PM
Sunday: Closed
Monday: 5 PM – 9 PM
Tuesday: 5 PM – 9 PM
Wednesday: 5 PM – 9 PM
Thursday: 5 PM – 9 PM
Friday: Closed
''',
),

];



