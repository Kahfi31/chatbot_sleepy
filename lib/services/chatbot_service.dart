import 'dart:math';

class ChatbotService {
  // Keywords untuk mendeteksi intent
  static const Map<String, List<String>> _intentKeywords = {
    'sleep_problem': [
      'susah tidur',
      'insomnia',
      'tidak bisa tidur',
      'sulit tidur',
      'tidur larut',
      'begadang',
      'tidak ngantuk',
      'mata tidak bisa terpejam',
    ],
    'sleep_quality': [
      'tidur tidak nyenyak',
      'sering terbangun',
      'tidur gelisah',
      'mimpi buruk',
      'tidur tidak berkualitas',
    ],
    'stress': [
      'stress',
      'cemas',
      'khawatir',
      'tegang',
      'gelisah',
      'pikiran tidak tenang',
      'banyak pikiran',
    ],
    'phone_usage': [
      'hp',
      'smartphone',
      'layar',
      'gadget',
      'main hp',
      'scroll',
      'sosmed',
      'media sosial',
    ],
    'breathing': [
      'pernafasan',
      'napas',
      'relax',
      'tenang',
      'meditasi',
      'teknik bernafas',
      'pernapasan',
    ],
    'alarm': [
      'alarm',
      'bangun pagi',
      'jam bangun',
      'waktu tidur',
      'jadwal tidur',
      'setel alarm',
    ],
  };

  // Response templates yang lebih natural
  static const Map<String, List<String>> _responseTemplates = {
    'sleep_problem': [
      "Hmm, aku lihat kamu mulai tidur rata-rata jam 00:15 sejak 4 hari lalu. Stress level-mu juga naik sedikit 📈 (detak jantung malam lebih tinggi). Dan kamu aktif menggunakan HP 15 menit sebelum tidur.",
      "Dari data yang aku lihat, kamu memang tidur agak larut nih. Rata-rata jam 00:15, dan stress level-mu juga naik. Plus kamu masih main HP 15 menit sebelum tidur.",
      "Aku perhatikan pola tidur kamu belakangan ini. Tidur jam 00:15, stress level naik, dan masih main HP sebelum tidur. Ini yang bikin susah tidur cepat.",
      "Susah tidur memang bikin frustasi ya. Biasanya ini karena otak masih aktif atau ada yang dipikirin. Kamu lagi stress atau ada masalah?",
      "Kalau susah tidur, biasanya ada yang mengganggu pikiran. Kamu lagi mikirin apa nih? Atau ada yang bikin cemas?",
    ],
    'sleep_quality': [
      "Tidur kamu memang tidak nyenyak belakangan ini. Bisa jadi karena stress atau kebiasaan main HP sebelum tidur.",
      "Dari data yang aku punya, kualitas tidur kamu menurun. Stress level naik dan masih aktif di HP sebelum tidur.",
      "Aku lihat tidur kamu tidak nyenyak. Biasanya ini karena stress atau kebiasaan yang kurang baik sebelum tidur.",
    ],
    'stress': [
      "Stress level kamu memang naik belakangan ini. Ini yang bikin susah tidur dan tidur tidak nyenyak.",
      "Aku lihat kamu stress. Ini yang bikin pola tidur kamu berubah dan susah tidur cepat.",
      "Stress memang bisa bikin susah tidur. Dari data yang aku punya, stress level kamu naik dan ini mempengaruhi tidur kamu.",
    ],
    'phone_usage': [
      "Main HP sebelum tidur memang bisa bikin susah tidur. Cahaya biru dari layar bisa mengganggu produksi melatonin.",
      "Aku lihat kamu masih main HP 15 menit sebelum tidur. Ini yang bikin susah tidur cepat.",
      "Cahaya dari HP bisa bikin otak kamu tetap aktif. Coba kurangi main HP sebelum tidur.",
    ],
    'breathing': [
      "Coba teknik pernafasan ini: Tarik napas 4 detik, tahan 7 detik, buang napas perlahan 8 detik. Lakukan 3-5 kali sebelum tidur.",
      "Teknik pernafasan bisa bantu relax. Tarik napas 4 detik, tahan 7 detik, buang napas 8 detik. Ulangi 3-5 kali.",
      "Untuk relax, coba teknik 4-7-8: Tarik napas 4 detik, tahan 7 detik, buang napas 8 detik. Lakukan beberapa kali.",
    ],
    'alarm': [
      "Coba tidur jam 22.00 malam ini. Ini akan bantu tubuh kamu terbiasa dengan jadwal tidur yang lebih baik.",
      "Setel alarm untuk tidur jam 22.00. Ini akan bantu kamu punya pola tidur yang lebih teratur.",
      "Coba tidur lebih awal, jam 22.00. Ini akan bantu tubuh kamu terbiasa dengan jadwal yang lebih sehat.",
    ],
  };

  // Tips dan saran yang lebih personal
  static const List<String> _personalTips = [
    "Coba kurangi melihat layar sebelum tidur 🔴",
    "Lakukan 3x pernafasan dalam 10 menit sebelum tidur 🧘‍♀️",
    "Coba tidur jam 22.00 malam ini 🌙",
    "Buat kamar tidur lebih gelap dan sejuk",
    "Hindari kafein setelah jam 2 siang",
    "Buat rutinitas sebelum tidur yang menenangkan",
    "Coba baca buku atau dengar musik yang menenangkan",
    "Jangan makan berat 2 jam sebelum tidur",
  ];

  // Greeting responses yang lebih natural
  static const List<String> _greetings = [
    "Hallo! Ada yang bisa aku bantu hari ini?",
    "Hi! Gimana kabar kamu hari ini? Ada yang bisa aku bantu?",
    "Halo! Ada yang mengganggu tidur kamu belakangan ini?",
    "Hi! Kamu baik-baik saja? Ada masalah dengan tidur?",
    "Hallo! Ada yang bisa aku bantu terkait tidur kamu?",
  ];

  // Follow-up questions yang lebih natural
  static const List<String> _followUpQuestions = [
    "Solusinya gimana? tolong berikan rekomendasi kamu!",
    "Terus gimana dong? Ada tips yang bisa kamu kasih?",
    "Jadi harus gimana nih? Ada saran dari kamu?",
    "Terus solusinya apa? Bisa kasih rekomendasi?",
    "Jadi harus ngapain? Ada tips yang bisa bantu?",
  ];

  static String generateResponse(String userMessage) {
    String message = userMessage.toLowerCase();

    // Deteksi intent
    String? detectedIntent = _detectIntent(message);

    // Generate response berdasarkan intent
    if (detectedIntent != null) {
      return _generateIntentResponse(detectedIntent);
    }

    // Jika tidak ada intent yang cocok, cek apakah terkait tidur
    if (_isSleepRelated(message)) {
      return _generateSleepResponse(message);
    }

    // Jika tidak ada intent yang cocok, gunakan fallback
    return _generateFallbackResponse();
  }

  // Tambahkan method untuk mendeteksi sleep-related keywords
  static bool _isSleepRelated(String message) {
    List<String> sleepKeywords = [
      'tidur',
      'sleep',
      'insomnia',
      'begadang',
      'ngantuk',
      'mata',
      'kepikiran',
      'stress',
      'cemas',
      'khawatir',
      'gelisah',
      'pikiran',
    ];

    return sleepKeywords.any((keyword) => message.contains(keyword));
  }

  static String? _detectIntent(String message) {
    for (String intent in _intentKeywords.keys) {
      for (String keyword in _intentKeywords[intent]!) {
        if (message.contains(keyword)) {
          return intent;
        }
      }
    }
    return null;
  }

  static String _generateIntentResponse(String intent) {
    List<String> templates = _responseTemplates[intent] ?? [];
    if (templates.isNotEmpty) {
      // Pilih template secara random untuk variasi
      String template = templates[Random().nextInt(templates.length)];

      // Tambahkan tips jika relevan
      if (intent == 'sleep_problem' || intent == 'sleep_quality') {
        List<String> relevantTips = _getRelevantTips(intent);
        if (relevantTips.isNotEmpty) {
          template +=
              "\n\nCoba deh kamu lakuin ini berdasarkan rekomendasi dari aku:\n";
          for (String tip in relevantTips.take(3)) {
            template += "• $tip\n";
          }
        }
      }

      return template;
    }
    return _generateFallbackResponse();
  }

  static List<String> _getRelevantTips(String intent) {
    switch (intent) {
      case 'sleep_problem':
      case 'sleep_quality':
        return _personalTips.take(3).toList();
      case 'breathing':
        return ["Lakukan ini 3-5 kali sebelum tidur 🧘‍♀️"];
      default:
        return [];
    }
  }

  static String _generateFallbackResponse() {
    List<String> fallbacks = [
      "Hmm, bisa kamu jelasin lebih detail lagi?",
      "Aku kurang paham maksud kamu. Bisa dijelasin lagi?",
      "Maaf, aku tidak mengerti. Bisa kamu jelasin dengan cara lain?",
      "Hmm, bisa kamu ceritain lebih lengkap?",
      "Aku butuh info lebih banyak untuk bantu kamu.",
    ];
    return fallbacks[Random().nextInt(fallbacks.length)];
  }

  // Tambahkan response khusus untuk masalah tidur
  static String _generateSleepResponse(String message) {
    // Analisis pesan untuk memberikan response yang lebih personal
    if (message.contains('ga bisa') || message.contains('tidak bisa')) {
      List<String> responses = [
        "Hmm, kalau ga bisa tidur biasanya ada yang mengganggu pikiran. Kamu lagi mikirin apa nih?",
        "Susah tidur memang bikin frustasi ya. Biasanya ini karena otak masih aktif. Kamu stress atau ada masalah?",
        "Kalau ga bisa tidur, biasanya ada yang dipikirin. Kamu lagi cemas atau khawatir tentang sesuatu?",
        "Aku paham banget rasanya ga bisa tidur. Biasanya ini karena pikiran tidak tenang. Kamu lagi mikirin apa?",
        "Susah tidur memang bikin capek. Biasanya ada yang mengganggu pikiran. Kamu lagi ada masalah?",
      ];
      return responses[Random().nextInt(responses.length)];
    } else if (message.contains('kepikiran') || message.contains('mikirin')) {
      List<String> responses = [
        "Ah, jadi kamu susah tidur karena kepikiran terus ya. Biasanya ini karena ada yang mengganggu pikiran. Bisa ceritain apa yang bikin kamu kepikiran?",
        "Kalau kepikiran terus memang susah tidur. Biasanya ini karena otak masih aktif. Kamu lagi mikirin apa nih?",
        "Kepikiran terus memang bikin susah tidur. Biasanya ada yang mengganggu pikiran. Kamu stress atau ada masalah?",
        "Ah, jadi masalahnya karena kepikiran ya. Biasanya ini karena ada yang bikin cemas. Kamu lagi mikirin apa?",
        "Kalau kepikiran terus memang ga bisa tidur. Biasanya ada yang mengganggu pikiran. Kamu lagi ada masalah?",
      ];
      return responses[Random().nextInt(responses.length)];
    } else {
      List<String> responses = [
        "Hmm, aku lihat kamu ada masalah dengan tidur. Biasanya ini karena stress atau pikiran yang tidak tenang. Coba ceritain lebih detail apa yang bikin kamu susah tidur?",
        "Masalah tidur memang sering terjadi kalau ada yang dipikirin. Kamu stress atau ada yang mengganggu pikiran kamu?",
        "Aku paham banget rasanya susah tidur. Biasanya ini karena otak masih aktif. Kamu lagi mikirin apa nih?",
        "Susah tidur memang bikin frustasi. Coba ceritain apa yang bikin kamu tidak bisa tidur? Mungkin aku bisa bantu kasih saran.",
        "Kalau susah tidur, biasanya ada yang mengganggu pikiran. Kamu lagi ada masalah atau stress?",
      ];
      return responses[Random().nextInt(responses.length)];
    }
  }

  static String getGreeting() {
    return _greetings[Random().nextInt(_greetings.length)];
  }

  static String getFollowUpQuestion() {
    return _followUpQuestions[Random().nextInt(_followUpQuestions.length)];
  }

  // Simulasi delay untuk membuat response lebih natural
  static Future<void> simulateTyping() async {
    await Future.delayed(Duration(milliseconds: 500 + Random().nextInt(1000)));
  }

  // Tambahkan emoji dan formatting yang lebih natural
  static String addNaturalFormatting(String text) {
    // Analisis text untuk memberikan emoji yang sesuai
    if (text.toLowerCase().contains('tidur') ||
        text.toLowerCase().contains('sleep')) {
      List<String> sleepEmojis = ['🌙', '😴', '🧘‍♀️', '😌', '💤', '🛏️'];
      if (Random().nextDouble() < 0.5) {
        text += ' ${sleepEmojis[Random().nextInt(sleepEmojis.length)]}';
      }
    } else if (text.toLowerCase().contains('stress') ||
        text.toLowerCase().contains('cemas')) {
      List<String> stressEmojis = ['😰', '😟', '🤔', '😌', '💭', '🧘‍♀️'];
      if (Random().nextDouble() < 0.5) {
        text += ' ${stressEmojis[Random().nextInt(stressEmojis.length)]}';
      }
    } else {
      List<String> generalEmojis = ['😊', '👍', '💡', '🤔', '😌', '✨'];
      if (Random().nextDouble() < 0.3) {
        text += ' ${generalEmojis[Random().nextInt(generalEmojis.length)]}';
      }
    }

    return text;
  }
}
