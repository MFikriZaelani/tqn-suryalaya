import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:doa_app/models/tanbih_model.dart';
import 'package:doa_app/models/silsilah_model.dart';
import 'package:doa_app/models/mengenal_tqn_model.dart';
import 'package:doa_app/models/dzikir_wiridan_model.dart';
import 'package:doa_app/models/dzikir_khatam_model.dart';
import 'package:doa_app/models/tawasul_model.dart';
import 'package:doa_app/services/hijri_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TanbihModel & JSON Schema Tests', () {
    test('Should parse tanbih.json correctly with both ID and Sunda versions', () {
      final file = File('assets/data/tanbih.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final tanbih = TanbihModel.fromJson(data);

      expect(tanbih.judul, equals('Tanbih'));
      expect(tanbih.versi.length, equals(2));

      // Test Indonesian Version
      final versiId = tanbih.getVersi('id');
      expect(versiId, isNotNull);
      expect(versiId!.label, equals('Bahasa Indonesia'));
      expect(versiId.paragraf.isNotEmpty, isTrue);

      // Verify paragraph types exist
      final types = versiId.paragraf.map((p) => p.tipe).toSet();
      expect(types.contains('pembuka'), isTrue);
      expect(types.contains('isi'), isTrue);
      expect(types.contains('poin_list'), isTrue);
      expect(types.contains('kutipan_ayat'), isTrue);
      expect(types.contains('penutup'), isTrue);

      // Test Sundanese Version
      final versiSu = tanbih.getVersi('su');
      expect(versiSu, isNotNull);
      expect(versiSu!.label, equals('Basa Sunda'));
      expect(versiSu.ranggeuyanMutiara.length, equals(5));
      expect(versiSu.ranggeuyanMutiara.first, contains('Ulah ngewa ka ulama sajaman'));
    });
  });

  group('SilsilahModel & JSON Schema Tests', () {
    test('Should parse silsilah.json correctly with revised 37 entries', () {
      final file = File('assets/data/silsilah.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final silsilah = SilsilahModel.fromJson(data);

      expect(silsilah.urutan.length, equals(37));

      // Test Entry #1
      final entry1 = silsilah.urutan[0];
      expect(entry1.no, equals(1));
      expect(entry1.arab.isNotEmpty, isTrue);
      expect(entry1.latin, contains('Robbul Arbabi'));

      // Test Entry #36 (Abah Sepuh)
      final entry36 = silsilah.urutan[35];
      expect(entry36.no, equals(36));
      expect(entry36.latin, contains('Syeikh Abdullah Mubarok bin Nur Muhammad'));

      // Test Entry #37 (Abah Anom)
      final entry37 = silsilah.urutan[36];
      expect(entry37.no, equals(37));
      expect(entry37.latin, contains('Syaikh Ahmad Shohibulwafa Tajul Arifin'));
    });
  });

  group('MengenalTqnModel & JSON Schema Tests', () {
    test('Should parse mengenal_tqn.json correctly with 7 main sections and manaqib audio', () {
      final file = File('assets/data/mengenal_tqn.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final tqn = MengenalTqnData.fromJson(data);

      expect(tqn.judul, equals('Mengenal TQN Lebih Dekat'));
      expect(tqn.bagian.length, equals(7));

      // Check all 7 sections
      expect(tqn.getBagian('asal_usul_tqn'), isNotNull);
      expect(tqn.getBagian('sejarah_pesantren_suryalaya'), isNotNull);
      expect(tqn.getBagian('riwayat_abah_sepuh'), isNotNull);
      expect(tqn.getBagian('riwayat_abah_anom'), isNotNull);
      expect(tqn.getBagian('sejarah_tqn'), isNotNull);
      expect(tqn.getBagian('wakil_talkin'), isNotNull);
      expect(tqn.getBagian('manaqib'), isNotNull);

      // Verify manaqib section has audio bani_hasyim.mp3
      final manaqib = tqn.getBagian('manaqib');
      expect(manaqib!.audio, equals('assets/data/bani_hasyim.mp3'));

      // Verify audio file actually exists on disk
      expect(File(manaqib.audio!).existsSync(), isTrue);
    });
  });

  group('DzikirWiridanModel & Audio Tests', () {
    test('Should parse dikir_wiridan.json correctly and include audio dikir_wiridan.mp3', () {
      final file = File('assets/data/dikir_wiridan.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final dzikir = DzikirWiridanModel.fromJson(data);

      expect(dzikir.judul, contains('Amalan Sehari-hari'));
      expect(dzikir.audio, equals('assets/data/dikir_wiridan.mp3'));
      expect(File(dzikir.audio!).existsSync(), isTrue);
      expect(dzikir.bagian.isNotEmpty, isTrue);
      expect(dzikir.tawajjuh, isNotNull);
    });
  });

  group('DzikirKhatamModel & Audio Tests', () {
    test('Should parse dikir_khatam.json correctly and include audio dikir_khatam.mp3', () {
      final file = File('assets/data/dikir_khatam.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final khatam = DzikirKhatamModel.fromJson(data);

      expect(khatam.judul, contains('Khataman'));
      expect(khatam.audio, equals('assets/data/dikir_khatam.mp3'));
      expect(File(khatam.audio!).existsSync(), isTrue);
      expect(khatam.bagian.length, equals(5));

      // Verify Part 1 (Hadlrat)
      expect(khatam.bagian[0].item.length, equals(7));

      // Verify Part 5 (Shalawat Bani Hasyim)
      expect(khatam.bagian[4].item.first.nama, equals('Shalawat Bani Hasyim'));
    });
  });

  group('TawasulModel Tests', () {
    test('Should parse tawasul.json correctly', () {
      final file = File('assets/data/tawasul.json');
      expect(file.existsSync(), isTrue);

      final jsonStr = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonStr);
      final tawasul = TawasulModel.fromJson(data);

      expect(tawasul.judul.toLowerCase(), contains('tawas'));
      expect(tawasul.urutan.isNotEmpty, isTrue);
    });
  });

  group('HijriService Tests', () {
    test('Should calculate Manaqiban date and shift Friday (11 Hijri) to Saturday (12 Hijri)', () {
      final date = DateTime(2026, 1, 1);
      final hijri = HijriService.getHijriFromDate(date);
      expect(hijri.hYear, greaterThan(1400));

      final nextManaqiban = HijriService.getNextManaqibanInfo(fromDate: date);
      expect(nextManaqiban.daysRemaining, greaterThanOrEqualTo(0));

      // Jika jatuh di hari Sabtu karena pengalihan dari Jumat, tanggalnya adalah 12 Hijriah
      if (nextManaqiban.isShifted) {
        expect(nextManaqiban.masehiDate.weekday, equals(DateTime.saturday));
        expect(nextManaqiban.hijriDate.hDay, equals(12));
      } else {
        expect(nextManaqiban.hijriDate.hDay, equals(11));
        expect(nextManaqiban.masehiDate.weekday, isNot(equals(DateTime.friday)));
      }

      // Verifikasi logika pengalihan:
      // Temukan tanggal 11 Hijriah yang jatuh pada hari Jumat
      DateTime? testFriday11;
      for (int i = 0; i < 365; i++) {
        final d = date.add(Duration(days: i));
        final h = HijriService.getHijriFromDate(d);
        if (h.hDay == 11 && d.weekday == DateTime.friday) {
          testFriday11 = d;
          break;
        }
      }

      if (testFriday11 != null) {
        final saturday12 = testFriday11.add(const Duration(days: 1));
        
        // Pada hari Jumat (11 Hijriah), tidak boleh dianggap hari manaqiban
        expect(HijriService.isManaqibanDate(testFriday11), isFalse);
        expect(HijriService.isShiftedFromFriday(testFriday11), isTrue);

        // Pada hari Sabtu (12 Hijriah), harus dianggap hari manaqiban hasil pengalihan
        expect(HijriService.isManaqibanDate(saturday12), isTrue);
        expect(HijriService.isShiftedManaqiban(saturday12), isTrue);
      }
    });
  });
}
