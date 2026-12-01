import 'dart:convert';
import 'dart:io';

void main() {
  final murattalFile = File('tool/licensing/atcovi_discovered_surahs.json');
  final murattalData = jsonDecode(murattalFile.readAsStringSync()) as Map<String, dynamic>;

  final full114 = <int, Map<String, dynamic>>{};

  // Add all murattal surahs
  murattalData.forEach((k, v) {
    final s = int.parse(k);
    full114[s] = v as Map<String, dynamic>;
  });

  // Add 37-46 mujawwad
  final mujawwad = {
    37: {
      'title': 'File:Chapter 37, As-Saaffat (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/c/c7/Chapter_37%2C_As-Saaffat_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    38: {
      'title': 'File:Chapter 38, Sad (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/7/7a/Chapter_38%2C_Sad_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    39: {
      'title': 'File:Chapter 39, Az-Zumar (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/a/ac/Chapter_39%2C_Az-Zumar_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    40: {
      'title': 'File:Chapter 40, Ghafir (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/f/f0/Chapter_40%2C_Ghafir_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    41: {
      'title': 'File:Chapter 41, Fussilat (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/b/bb/Chapter_41%2C_Fussilat_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    42: {
      'title': 'File:Chapter 42, Ash-Shura (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/0/01/Chapter_42%2C_Ash-Shura_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    43: {
      'title': 'File:Chapter 43, Az-Zukhruf (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/b/b3/Chapter_43%2C_Az-Zukhruf_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    44: {
      'title': 'File:Chapter 44, Ad-Dukhan (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/d/dc/Chapter_44%2C_Ad-Dukhan_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    45: {
      'title': 'File:Chapter 45, Al-Jathiya (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/1/13/Chapter_45%2C_Al-Jathiya_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
    46: {
      'title': 'File:Chapter 46, Al-Ahqaf (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
      'url': 'https://upload.wikimedia.org/wikipedia/commons/1/1c/Chapter_46%2C_Al-Ahqaf_%28Mujawwad%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
      'license': 'CC BY-SA 4.0',
      'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0',
    },
  };

  mujawwad.forEach((k, v) {
    full114[k] = v;
  });

  print('Total Surahs in merged collection: ${full114.length}');
  assert(full114.length == 114, 'Must have exactly 114 Surahs');

  // Clean URLs: strip URL parameters like ?utm_source=...
  for (final s in full114.keys) {
    var u = full114[s]!['url'] as String;
    if (u.contains('?')) {
      u = u.substring(0, u.indexOf('?'));
    }
    full114[s]!['url'] = u;

    // Normalize license string
    var lic = full114[s]!['license'] as String;
    if (lic.contains('CC0')) {
      full114[s]!['license'] = 'CC0 1.0 Universal';
      full114[s]!['licenseUrl'] = 'https://creativecommons.org/publicdomain/zero/1.0/';
    } else if (lic.contains('CC BY-SA')) {
      full114[s]!['license'] = 'CC BY-SA 4.0 International';
      full114[s]!['licenseUrl'] = 'https://creativecommons.org/licenses/by-sa/4.0/';
    }
  }

  // Save JSON
  final jsonFile = File('tool/licensing/aaqib_azeez_complete_114.json');
  jsonFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(
    full114.map((k, v) => MapEntry(k.toString(), v)),
  ));
  print('Saved complete dataset to ${jsonFile.path}');

  // Print statistics
  final cc0Count = full114.values.where((v) => v['license'] == 'CC0 1.0 Universal').length;
  final ccBySaCount = full114.values.where((v) => v['license'] == 'CC BY-SA 4.0 International').length;
  print('License breakdown: $cc0Count CC0 1.0 Universal, $ccBySaCount CC BY-SA 4.0 International');
}
