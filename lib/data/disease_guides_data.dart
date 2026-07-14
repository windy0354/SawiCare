import 'package:flutter/material.dart';

import '../models/disease_guide.dart';

/// Static repository of all disease/pest guide entries.
/// Add new entries here — they will automatically appear in the info screen.
const List<DiseaseGuide> kDiseaseGuides = [
  // ──────────────────────────────────────────────
  // HAMA
  // ──────────────────────────────────────────────
  DiseaseGuide(
    title: 'Hama Ulat',
    shortDescription:
        'Ulat daun adalah hama yang paling sering menyerang tanaman sawi di Indonesia.',
    badge: 'Hama',
    icon: Icons.bug_report_rounded,
    sections: [
      GuideSection(
        heading: 'Penjelasan',
        body:
            'Ulat daun adalah hama yang paling sering menyerang tanaman sawi di Indonesia. '
            'Hama ini berasal dari telur yang diletakkan oleh kupu-kupu kecil bernama '
            'Plutella xylostella di permukaan daun sawi. Kalau dibiarkan, hama ini bisa '
            'merusak hampir seluruh daun tanaman sawi dalam waktu yang sangat singkat.',
      ),
      GuideSection(
        heading: 'Ciri-ciri Tanaman yang Diserang',
        body:
            'Tanda pertama yang biasanya terlihat adalah adanya lubang-lubang kecil tidak '
            'beraturan di permukaan daun. Ulat ini tidak langsung memakan daun sampai habis, '
            'melainkan hanya menggerogoti lapisan atas daun sehingga menyisakan lapisan tipis '
            'seperti plastik bening yang tembus cahaya — petani sering menyebutnya seperti '
            'daun yang "dijendela". Kalau dilihat lebih dekat, akan tampak ulat-ulat kecil '
            'berwarna hijau muda berukuran sekitar 8–12 mm yang bergerak lincah dan langsung '
            'menjatuhkan diri ke tanah dengan benang sutera ketika merasa terancam. Kotoran '
            'ulat berupa butiran-butiran hijau kecil juga sering terlihat di permukaan daun '
            'atau di bawah tanaman.',
      ),
      GuideSection(
        heading: 'Kenapa Hama Ini Berbahaya',
        body:
            'Ulat daun berkembang biak sangat cepat. Satu ekor kupu-kupu betina bisa meletakkan '
            'hingga 150 butir telur dalam hidupnya, dan telur tersebut bisa menetas hanya dalam '
            'waktu 3–5 hari. Dalam satu musim tanam, bisa ada 4 sampai 6 generasi ulat yang '
            'menyerang secara bergiliran, sehingga kalau tidak segera dikendalikan, populasinya '
            'bisa meledak dan merusak seluruh kebun sawi dalam waktu 1–2 minggu saja. Selain itu, '
            'ulat ini juga dikenal sudah kebal terhadap beberapa jenis pestisida kimia karena '
            'sering terpapar secara berulang.',
      ),
      GuideSection(
        heading: 'Kapan Paling Banyak Muncul',
        body:
            'Ulat daun paling banyak muncul pada musim kemarau dengan suhu panas dan udara kering, '
            'yaitu suhu sekitar 25–32°C. Tanaman sawi yang ditanam terus-menerus tanpa jeda di '
            'lahan yang sama juga membuat populasi ulat terus bertambah karena tidak ada waktu bagi '
            'hama untuk berkurang secara alami. Serangan juga lebih parah di kebun yang jarang '
            'diperiksa dan tidak ada musuh alami seperti lebah parasit atau laba-laba yang membantu '
            'mengendalikannya.',
      ),
      GuideSection(
        heading: 'Siklus Hidup Ulat Daun',
        body:
            'Kupu-kupu kecil Plutella xylostella meletakkan telurnya di permukaan bawah daun sawi '
            'dalam kelompok kecil 1–3 butir. Telur menetas menjadi ulat kecil dalam 3–5 hari, lalu '
            'ulat memakan daun selama sekitar 10–14 hari sambil terus tumbuh dan berganti kulit '
            'sebanyak 4 kali. Setelah itu ulat membentuk kepompong tipis seperti jaring di permukaan '
            'daun atau batang selama 5–7 hari, dan akhirnya menjadi kupu-kupu dewasa yang siap '
            'bertelur kembali. Satu siklus hidup penuh hanya membutuhkan waktu sekitar 3 minggu, '
            'itulah mengapa populasinya bisa meledak dengan sangat cepat.',
      ),
      GuideSection(
        heading: 'Cara Mengatasi dan Mencegah',
        body:
            'Pertama, periksa tanaman setiap pagi dan sore, terutama di bagian bawah daun tempat '
            'ulat biasanya bersembunyi dan bertelur — kalau jumlahnya masih sedikit, ulat dan '
            'telurnya bisa langsung diambil dengan tangan lalu dimusnahkan. Kedua, pasang perangkap '
            'kupu-kupu menggunakan lampu kuning atau perangkap feromon yang dijual di toko pertanian '
            'untuk mengurangi populasi kupu-kupu dewasa sebelum sempat bertelur. Ketiga, manfaatkan '
            'musuh alami dengan tidak sembarangan menyemprot pestisida kimia agar serangga berguna '
            'seperti lebah parasit dan laba-laba tetap hidup dan membantu mengendalikan ulat secara '
            'alami. Keempat, semprot dengan pestisida biologis berbahan Bacillus thuringiensis (Bt) '
            'yang aman bagi manusia dan lingkungan — caranya cukup larutkan sesuai petunjuk di '
            'kemasan dan semprot ke seluruh permukaan daun terutama bagian bawah.',
      ),
      GuideSection(
        heading: 'Penanganan Secara Kimia (Insektisida)',
        body:
            'Jika serangan sudah parah dan pestisida biologis tidak cukup, gunakan insektisida kimia '
            'untuk mengendalikan ulat dan kutu-kutuan pada tanaman sawi. Insektisida berbahan aktif '
            'emamektin benzoat atau klorantraniliprol efektif untuk membasmi ulat daun, sedangkan '
            'untuk kutu daun bisa menggunakan insektisida berbahan aktif imidakloprid atau '
            'asetamiprid. Gunakan sesuai dosis anjuran yang tertera di kemasan, dan ganti jenis '
            'insektisida secara bergantian agar hama tidak menjadi kebal. Perhatikan masa tunggu '
            'panen setelah penyemprotan agar sayuran aman dikonsumsi.',
      ),
      GuideSection(
        heading: 'Pencegahan Jangka Panjang',
        body:
            'Setelah panen, bajak atau gemburkan tanah agar kepompong dan telur ulat yang tersisa '
            'di tanah terkena sinar matahari dan mati. Lakukan rotasi tanam dengan tanaman selain '
            'sawi atau sayuran daun lainnya minimal satu musim agar siklus hidup ulat terputus. '
            'Tanam tanaman pengusir hama di sekitar kebun sawi seperti bawang merah atau kemangi, '
            'karena baunya tidak disukai oleh kupu-kupu Plutella xylostella.',
      ),
    ],
  ),

  // ──────────────────────────────────────────────
  // PENYAKIT
  // ──────────────────────────────────────────────
  DiseaseGuide(
    title: 'Bercak Daun',
    shortDescription:
        'Penyakit jamur yang menyebabkan bercak cokelat pada daun.',
    badge: 'Penyakit',
    icon: Icons.grain_rounded,
    sections: [
      GuideSection(
        heading: 'Penjelasan',
        body:
            'Bercak daun adalah penyakit yang disebabkan oleh jamur patogen yang menyerang '
            'permukaan daun sawi. Penyakit ini ditandai dengan munculnya bercak-bercak berwarna '
            'cokelat atau kehitaman pada daun yang bisa menyebar jika tidak segera ditangani. '
            'Penyakit ini sering muncul pada kondisi lembap dan curah hujan tinggi.',
      ),
      GuideSection(
        heading: 'Penanganan Secara Kimia (Fungisida)',
        body:
            'Untuk mengatasi bercak daun, gunakan fungisida sesuai dosis anjuran yang tertera '
            'pada kemasan. Buang terlebih dahulu daun-daun yang sudah terinfeksi parah agar '
            'penyebaran jamur tidak meluas ke daun yang masih sehat. Pastikan drainase lahan '
            'baik untuk mengurangi kelembapan berlebih yang menjadi kondisi ideal bagi '
            'perkembangan jamur patogen.',
      ),
      GuideSection(
        heading: 'Pencegahan Alternatif',
        body:
            'Sebagai pencegahan alternatif, tanaman sawi dapat disemprot (di-spray) dengan air '
            'tawar di pagi hari sebelum matahari terbit. Penyemprotan air tawar ini membantu '
            'membersihkan spora jamur yang menempel di permukaan daun sebelum sempat berkembang. '
            'Selain itu, jika tanaman terkena hujan di siang hari, segera semprot kembali '
            'dengan air tawar setelah hujan berhenti. Hal ini penting karena air hujan yang '
            'tertinggal di permukaan daun bisa menjadi media perkembangan jamur penyebab '
            'bercak daun, terutama jika dikombinasikan dengan suhu hangat setelah hujan.',
      ),
    ],
  ),
];
