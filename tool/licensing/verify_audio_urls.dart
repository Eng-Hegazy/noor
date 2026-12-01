import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0';

  final surahs = {
    1: 'https://upload.wikimedia.org/wikipedia/commons/5/5f/Chapter_1%2C_Al-Fatiha_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    67: 'https://upload.wikimedia.org/wikipedia/commons/6/6e/Chapter_67%2C_Al-Mulk_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    78: 'https://upload.wikimedia.org/wikipedia/commons/3/38/Chapter_78%2C_An-Naba_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    103: 'https://upload.wikimedia.org/wikipedia/commons/1/19/Chapter_103%2C_Al-Asr_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    108: 'https://upload.wikimedia.org/wikipedia/commons/9/91/Chapter_108%2C_Al-Kawthar_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    112: 'https://upload.wikimedia.org/wikipedia/commons/2/20/Chapter_112%2C_Al-Ikhlas_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    113: 'https://upload.wikimedia.org/wikipedia/commons/b/b4/Chapter_113%2C_Al-Falaq_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
    114: 'https://upload.wikimedia.org/wikipedia/commons/a/a4/Chapter_114%2C_Al-Nas_%28Murattal%29_-_Recitation_of_the_Holy_Qur%27an.mp3',
  };

  print('Verifying exact coverage and HTTP status for all 8 surahs:');
  for (final entry in surahs.entries) {
    final s = entry.key;
    final url = entry.value;
    try {
      final req = await client.headUrl(Uri.parse(url));
      final res = await req.close();
      final len = res.headers.value('content-length') ?? 'unknown';
      final type = res.headers.value('content-type') ?? 'unknown';
      print('Surah $s: HTTP ${res.statusCode} | Length: $len bytes | Type: $type');
    } catch (e) {
      print('Surah $s: ERROR $e');
    }
  }
  client.close();
}
