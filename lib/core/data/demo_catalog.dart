import 'catalog_models.dart';

/// Seed content for the redesigned screens.
///
/// The screens render whatever a repository hands them; until the matching API
/// endpoints are wired up this stands in, so every screen has realistic Kurdish
/// content instead of empty lists. Swap the getters for API calls one at a time
/// — nothing above this file needs to change.
class DemoCatalog {
  DemoCatalog._();

  static const List<Doctor> doctors = [
    Doctor(
      id: 'd1',
      name: 'د. ئارام محمد',
      speciality: 'پسپۆڕی دڵ و خوێنبەرەکان',
      city: 'هەولێر',
      rating: 4.9,
      reviewCount: 128,
      fee: 25000,
      image: 'assets/images/doctor1.png',
      yearsExperience: 12,
      about:
          'پسپۆڕی نەخۆشییەکانی دڵ و خوێنبەرەکان، خاوەنی ١٢ ساڵ ئەزموون لە '
          'چاودێری و چارەسەری نەخۆشە دڵییەکان. بڕوانامەی بەرزی لە زانکۆی '
          'هەولێر وەرگرتووە و ئەندامی کۆمەڵەی دڵناسانی عێراقە.',
      services: [
        'تاقیکردنەوەی دڵ',
        'ئێلێکترۆکاردیۆگرام (ECG)',
        'پشکنینی فشاری خوێن',
        'ڕاوێژی دوای نەشتەرگەری',
      ],
    ),
    Doctor(
      id: 'd2',
      name: 'د. لەیلا احمد',
      speciality: 'پسپۆڕی منداڵان',
      city: 'سلێمانی',
      rating: 4.8,
      reviewCount: 96,
      fee: 20000,
      image: 'assets/images/doctor2.png',
      yearsExperience: 9,
      about:
          'پسپۆڕی نەخۆشییەکانی منداڵان و نوێزادان، تایبەتمەند لە چاودێری '
          'گەشەکردن و کوتانی منداڵان.',
      services: [
        'پشکنینی گشتی منداڵ',
        'بەرنامەی کوتان',
        'چاودێری نوێزاد',
        'ڕاوێژی خۆراک',
      ],
    ),
    Doctor(
      id: 'd3',
      name: 'د. سامان یاسین',
      speciality: 'پسپۆڕی ناوخۆیی',
      city: 'دهۆک',
      rating: 4.7,
      reviewCount: 74,
      fee: 20000,
      image: 'assets/images/doctor3.png',
      yearsExperience: 8,
      about:
          'پسپۆڕی نەخۆشییە ناوخۆییەکان، شارەزا لە دەستنیشانکردن و چارەسەری '
          'نەخۆشییە درێژخایەنەکان وەک شەکرە و فشاری خوێن.',
      services: [
        'پشکنینی گشتی',
        'چاودێری شەکرە',
        'چارەسەری فشاری خوێن',
        'شیکردنەوەی ئەنجامی تاقیگە',
      ],
    ),
    Doctor(
      id: 'd4',
      name: 'د. نەوزاد قادر',
      speciality: 'پسپۆڕی چاو',
      city: 'هەولێر',
      rating: 4.9,
      reviewCount: 110,
      fee: 30000,
      image: 'assets/images/doctor.png',
      yearsExperience: 15,
      about:
          'پسپۆڕی نەشتەرگەری چاو، خاوەنی ١٥ ساڵ ئەزموون لە نەشتەرگەری '
          'کاتاراکت و ڕاستکردنەوەی بینین بە لەیزەر.',
      services: [
        'پشکنینی بینین',
        'نەشتەرگەری کاتاراکت',
        'چارەسەری لەیزەر',
        'پێوانی فشاری چاو',
      ],
    ),
  ];

  static const List<Nurse> nurses = [
    Nurse(
      id: 'n1',
      name: 'پەرستار سارا',
      city: 'هەولێر',
      rating: 4.9,
      reviewCount: 98,
      yearsExperience: 8,
      image: 'assets/images/doctor2.png',
      services: [
        'پێچانەوەی برین',
        'دەرزی',
        'خزمەتگوزاری کانیولا',
        'چاودێری بەساڵاچووان',
      ],
    ),
    Nurse(
      id: 'n2',
      name: 'پەرستار دینا',
      city: 'سلێمانی',
      rating: 4.8,
      reviewCount: 62,
      yearsExperience: 5,
      image: 'assets/images/doctor1.png',
      services: ['دەرزی', 'وەرگرتنی نموونەی خوێن', 'پێوانی فشاری خوێن'],
    ),
    Nurse(
      id: 'n3',
      name: 'پەرستار تاڤگە',
      city: 'دهۆک',
      rating: 4.7,
      reviewCount: 51,
      yearsExperience: 6,
      image: 'assets/images/doctor3.png',
      services: ['پێچانەوەی برین', 'چاودێری دوای نەشتەرگەری', 'دەرزی'],
    ),
    Nurse(
      id: 'n4',
      name: 'پەرستار لینا',
      city: 'هەولێر',
      rating: 4.9,
      reviewCount: 87,
      yearsExperience: 7,
      image: 'assets/images/doctor.png',
      services: ['چاودێری منداڵ', 'دەرزی', 'خزمەتگوزاری کانیولا'],
    ),
  ];

  static const List<LabTest> _commonTests = [
    LabTest(id: 't1', name: 'CBC (شمارەی خوێن)', price: 10000),
    LabTest(id: 't2', name: 'Blood Sugar (شەکر)', price: 8000),
    LabTest(id: 't3', name: 'Lipid Profile (چەوری)', price: 20000),
    LabTest(id: 't4', name: 'Liver Function (جگەر)', price: 15000),
    LabTest(id: 't5', name: 'Kidney Function (گورچیلە)', price: 15000),
    LabTest(id: 't6', name: 'Vitamin D (ڤیتامین د)', price: 25000),
  ];

  static const List<Lab> labs = [
    Lab(
      id: 'l1',
      name: 'Kurdistan Medical Laboratory',
      city: 'هەولێر — نزیک شەقامی یەک',
      rating: 4.8,
      reviewCount: 256,
      distanceKm: 0.5,
      image: 'assets/images/lab1.jpg',
      about:
          'تاقیگەیەکی پزیشکی مۆدێرن بە ئامێری نوێ و تیمێکی پسپۆڕ. ئەنجامەکان '
          'لە هەمان ڕۆژدا ئامادە دەبن و بە شێوەی ئەلیکترۆنی دەگەیەنرێن.',
      tests: _commonTests,
    ),
    Lab(
      id: 'l2',
      name: 'City Lab',
      city: 'سلێمانی',
      rating: 4.6,
      reviewCount: 142,
      distanceKm: 1.2,
      image: 'assets/images/lab2.jpg',
      about: 'تاقیگەی شارستانی بۆ هەموو پشکنینە پزیشکییە گشتییەکان.',
      tests: _commonTests,
    ),
    Lab(
      id: 'l3',
      name: 'Medical Lab',
      city: 'دهۆک',
      rating: 4.7,
      reviewCount: 118,
      distanceKm: 2.0,
      image: 'assets/images/lab3.jpg',
      about: 'خزمەتگوزاری تاقیگەیی بە نرخی گونجاو و ئەنجامی خێرا.',
      tests: _commonTests,
    ),
    Lab(
      id: 'l4',
      name: 'Life Lab',
      city: 'هەولێر',
      rating: 4.5,
      reviewCount: 93,
      distanceKm: 3.1,
      image: 'assets/images/lab4.jpg',
      about: 'تاقیگەی ژیان، خاوەنی بڕوانامەی ISO 15189.',
      tests: _commonTests,
    ),
  ];

  static const List<Medicine> medicines = [
    Medicine(
      id: 'm1',
      name: 'Paracetamol 500mg',
      form: 'حەب',
      price: 1500,
      image: 'assets/images/medicine.png',
      description:
          'دەرمانێکی سووککەری ئازار و دابەزێنەری تا. بۆ سەرئێشە، ئازاری '
          'ماسولکە و تای سووک بەکاردێت. ڕۆژانە زۆرترین ٤ حەب.',
    ),
    Medicine(
      id: 'm2',
      name: 'Augmentin 1g',
      form: 'حەب',
      price: 2500,
      image: 'assets/images/medicine.png',
      description:
          'نەخشەبەندێکی دژە بەکتریایە بۆ چارەسەری هەوکردنە بەکتریاییەکان. '
          'تەنها بە ڕەچەتەی پزیشک بەکاربهێنە.',
    ),
    Medicine(
      id: 'm3',
      name: 'Vitamin C 1000mg',
      form: 'حەب',
      price: 1000,
      image: 'assets/images/medicine.png',
      description:
          'پاڵپشتی سیستەمی بەرگری لەش دەکات و یارمەتیدەرە لە هەرەسەکردنی '
          'ماندووبوون.',
    ),
    Medicine(
      id: 'm4',
      name: 'Brufen 400mg',
      form: 'حەب',
      price: 1800,
      image: 'assets/images/medicine.png',
      description:
          'دژە هەوکردنێکی نا-ستێرۆیدییە بۆ ئازار و هەوکردن. لەگەڵ خواردن '
          'بەکاربهێنە.',
    ),
  ];

  static const List<AppNotification> notifications = [
    AppNotification(
      id: 'x1',
      kind: NotifyKind.appointment,
      title: 'بیرخەرەوەی ژوانەکەت',
      body: 'ژوانەکەت لەگەڵ د. ئارام محمد سبەینێ کاتژمێر ٥:٠٠ی ئێوارە',
      timeAgo: '٢ خولەک',
      unread: true,
    ),
    AppNotification(
      id: 'x2',
      kind: NotifyKind.labResult,
      title: 'ئەنجامی تاقیگە',
      body: 'ئەنجامی پشکنینەکانت ئامادەیە بۆ داگرتن',
      timeAgo: '١٠ خولەک',
      unread: true,
    ),
    AppNotification(
      id: 'x3',
      kind: NotifyKind.medicine,
      title: 'بیرخەرەوەی دەرمان',
      body: 'کاتی وەرگرتنی Paracetamol 500mg هاتووە',
      timeAgo: '١ کاتژمێر',
    ),
    AppNotification(
      id: 'x4',
      kind: NotifyKind.nurse,
      title: 'سەردانی پەرستار',
      body: 'پەرستار سارا سبەینێ سەردانی ماڵەکەت دەکات',
      timeAgo: '٢ کاتژمێر',
    ),
  ];

  /// Booking slots shown on the doctor booking screen.
  static const List<String> timeSlots = [
    '09:00',
    '10:00',
    '12:00',
    '04:00',
    '05:00',
    '06:00',
    '07:00',
    '08:00',
    '09:30',
  ];
}
