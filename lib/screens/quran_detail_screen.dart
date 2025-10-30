import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../models/ayat.dart';
import '../providers/surah_provider.dart';

class QuranDetailScreen extends StatefulWidget {
  final Surah surah;
  const QuranDetailScreen({super.key, required this.surah});

  @override
  State<QuranDetailScreen> createState() => _QuranDetailScreenState();
}

class _QuranDetailScreenState extends State<QuranDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SurahProvider>(
        context,
        listen: false,
      ).fetchAyatList(widget.surah.nomor);
    });
  }

  @override
  Widget build(BuildContext context) {
    final surahProvider = Provider.of<SurahProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.surah.namaLatin} - ${widget.surah.arti}'),
            Text(
              '(${surahProvider.currentAyatCount} Ayat)',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
      body: surahProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : surahProvider.errorMessage.isNotEmpty
          ? Center(child: Text('Error: ${surahProvider.errorMessage}'))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: surahProvider.ayatList.length,
              itemBuilder: (context, index) {
                final ayat = surahProvider.ayatList[index];
                return AyatCard(ayat: ayat);
              },
            ),
    );
  }
}

// --- REVISI: Mengganti Visibility dengan 'if' condition ---

class AyatCard extends StatefulWidget {
  final Ayat ayat;
  const AyatCard({super.key, required this.ayat});

  @override
  State<AyatCard> createState() => _AyatCardState();
}

class _AyatCardState extends State<AyatCard> {
  bool _isTerjemahanVisible = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nomor Ayat dan Arab (Tetap sama)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.teal,
                  child: Text(
                    '${widget.ayat.nomorAyat}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      widget.ayat.teksArab,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 24,
                        fontFamily: 'LPMQ',
                        height: 2.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Tombol "Lihat Arti" (Tetap sama)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  child: Text(
                    _isTerjemahanVisible ? 'Sembunyikan Arti' : 'Lihat Arti',
                    style: TextStyle(color: Colors.teal, fontSize: 12),
                  ),
                  onPressed: () {
                    setState(() {
                      _isTerjemahanVisible = !_isTerjemahanVisible;
                    });
                  },
                ),
              ],
            ),

            // PERBAIKAN: Mengganti Visibility dengan 'if' condition
            if (_isTerjemahanVisible)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1, thickness: 0.5),
                  const SizedBox(height: 10),
                  Text(
                    // Kita tambahkan "Arti:" untuk debugging
                    'Arti: ${widget.ayat.terjemahan}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
