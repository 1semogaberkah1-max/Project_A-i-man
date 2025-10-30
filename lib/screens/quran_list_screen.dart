import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../providers/surah_provider.dart';
import 'quran_detail_screen.dart';

class QuranListScreen extends StatefulWidget {
  const QuranListScreen({super.key});

  @override
  State<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends State<QuranListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SurahProvider>(context, listen: false).fetchSurahList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SurahProvider>(
      builder: (context, surahProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Surah Al-Qur\'an'),
            backgroundColor: Colors.teal,
          ),
          body: surahProvider.isSurahListLoading
              ? const Center(child: CircularProgressIndicator())
              : surahProvider.errorMessage.isNotEmpty
              ? Center(child: Text('Error: ${surahProvider.errorMessage}'))
              : ListView.builder(
                  itemCount: surahProvider.surahList.length,
                  itemBuilder: (context, index) {
                    final surah = surahProvider.surahList[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade50,
                          child: Text(
                            '${surah.nomor}',
                            style: const TextStyle(
                              color: Colors.teal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text('${surah.namaLatin} (${surah.nama})'),

                        // PERBAIKAN: Hapus "jumlahAyat" dari subtitle ini
                        subtitle: Text(surah.arti),

                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  QuranDetailScreen(surah: surah),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
