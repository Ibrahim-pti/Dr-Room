/// Plain models shared by the doctor, lab, nurse and pharmacy screens.
///
/// They stay deliberately free of JSON logic: the screens render these, and a
/// repository is responsible for producing them from whatever the API returns.
library;

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.speciality,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.fee,
    required this.image,
    this.about = '',
    this.yearsExperience = 0,
    this.services = const [],
  });

  final String id;
  final String name;
  final String speciality;
  final String city;
  final double rating;
  final int reviewCount;

  /// Consultation price in IQD.
  final int fee;
  final String image;
  final String about;
  final int yearsExperience;
  final List<String> services;
}

class Nurse {
  const Nurse({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.yearsExperience,
    required this.image,
    this.services = const [],
  });

  final String id;
  final String name;
  final String city;
  final double rating;
  final int reviewCount;
  final int yearsExperience;
  final String image;
  final List<String> services;
}

class Lab {
  const Lab({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.image,
    this.about = '',
    this.tests = const [],
  });

  final String id;
  final String name;
  final String city;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String image;
  final String about;
  final List<LabTest> tests;
}

class LabTest {
  const LabTest({required this.id, required this.name, required this.price});

  final String id;
  final String name;

  /// Price in IQD.
  final int price;
}

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.form,
    required this.price,
    required this.image,
    this.description = '',
  });

  final String id;
  final String name;

  /// Tablet, syrup, capsule …
  final String form;

  /// Price in IQD.
  final int price;
  final String image;
  final String description;
}

/// What kind of event produced a notification — drives its icon and tint.
enum NotifyKind { appointment, labResult, medicine, nurse, order }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.unread = false,
  });

  final String id;
  final NotifyKind kind;
  final String title;
  final String body;
  final String timeAgo;
  final bool unread;
}

/// Formats an IQD amount the way every price in the design is written:
/// grouped thousands followed by the currency code.
String formatIqd(num amount) {
  final digits = amount.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '$buffer IQD';
}
