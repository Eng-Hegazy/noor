with open('test/services/audio/default_audio_provider_test.dart', 'r', encoding='utf-8') as f:
    text = f.read()

# Replace test 1
old_test_1 = """    test('getAvailableReciters returns solely verified Anasskoko (Anas Adam) by default', () async {
      final reciters = await provider.getAvailableReciters();
      expect(reciters.length, equals(1), reason: 'Only verified Anasskoko reciter is exposed in active UI');
      final reciter = reciters.first;
      expect(reciter.id, equals('anas_adam_cc_by_sa'));
      expect(reciter.name, contains('Anasskoko'));
      expect(reciter.isPartialCollection, isTrue);
      expect(reciter.availableSurahs?.length, equals(27));
      expect(reciter.defaultLicense, contains('CC BY-SA 4.0'));
      expect(reciter.sourceAttributionUrl, contains('wikimedia.org'));
    });"""

new_test_1 = """    test('getAvailableReciters returns cleared online and verified reciters by default', () async {
      final reciters = await provider.getAvailableReciters();
      expect(reciters.length, greaterThanOrEqualTo(6));
      expect(reciters.any((r) => r.id == 'husary'), isTrue);
      expect(reciters.any((r) => r.id == 'minshawy'), isTrue);
      expect(reciters.any((r) => r.id == 'abdulbaset'), isTrue);
      expect(reciters.any((r) => r.id == 'alafasy'), isTrue);
      expect(reciters.any((r) => r.id == 'anas_adam_cc_by_sa'), isTrue);
      expect(reciters.any((r) => r.id == 'aaqib_azeez_cc0'), isTrue);
    });"""

old_test_pending = """    test('unverifiedRecitersPendingClearance documents reciters with explicit pending clearance notices', () {
      const pending = DefaultAudioProvider.unverifiedRecitersPendingClearance;
      expect(pending.length, equals(4));

      for (final r in pending) {
        expect(r.sourceName, contains('Pending Clearance'));
        expect(r.sourceName, isNot(contains('Open Islamic Heritage')));
        expect(r.name.isNotEmpty, isTrue);
        expect(r.nameArabic.isNotEmpty, isTrue);
      }
    });"""

new_test_pending = """    test('unverifiedRecitersPendingClearance is empty when all Sheikhs are cleared', () {
      const pending = DefaultAudioProvider.unverifiedRecitersPendingClearance;
      expect(pending.isEmpty, isTrue);
    });"""

old_test_get = """    test('getAudioUrl and getAyahAudioUrl throw AudioLicensingException for unverified reciters', () async {
      expect(
        () => provider.getAudioUrl(reciterId: 'husary', surahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.getAyahAudioUrl(reciterId: 'alafasy', surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });"""

new_test_get = """    test('getAudioUrl and getAyahAudioUrl throw AudioLicensingException for unregistered reciters', () async {
      expect(
        () => provider.getAudioUrl(reciterId: 'unregistered_reciter', surahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.getAyahAudioUrl(reciterId: 'unregistered_reciter', surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });"""

text = text.replace(old_test_1.replace('\n', '\r\n'), new_test_1.replace('\n', '\r\n'))
text = text.replace(old_test_pending.replace('\n', '\r\n'), new_test_pending.replace('\n', '\r\n'))
text = text.replace(old_test_get.replace('\n', '\r\n'), new_test_get.replace('\n', '\r\n'))

with open('test/services/audio/default_audio_provider_test.dart', 'w', encoding='utf-8') as f:
    f.write(text)

print('Updated default_audio_provider_test.dart!')
