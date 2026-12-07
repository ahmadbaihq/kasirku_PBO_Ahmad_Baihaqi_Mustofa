import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/models.dart';

class DatabaseService {
  DatabaseService._internal();

  static final DatabaseService instance = DatabaseService._internal();

  late final Future<Database> _database = _open();

  Future<Database> get database => _database;

  Future<Database> _open() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }

    final path = kIsWeb
        ? 'kasirku_mini.db'
        : join(
            await getDatabasesPath(),
            'kasirku_mini.db',
          );

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE produk (
            kode TEXT PRIMARY KEY,
            nama TEXT NOT NULL,
            kategori TEXT NOT NULL,
            jenis TEXT NOT NULL,
            harga REAL NOT NULL,
            stok INTEGER NOT NULL,
            tersedia INTEGER NOT NULL,
            dingin INTEGER NOT NULL DEFAULT 0,
            catatan TEXT,
            waktuRestockTerakhir TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE transaksi (
            idTransaksi TEXT PRIMARY KEY,
            waktu TEXT NOT NULL,
            totalHarga REAL NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE item_transaksi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            idTransaksi TEXT NOT NULL,
            kodeProduk TEXT NOT NULL,
            namaSaatTransaksi TEXT NOT NULL,
            kategoriSaatTransaksi TEXT NOT NULL,
            jenisSaatTransaksi TEXT NOT NULL,
            hargaSaatTransaksi REAL NOT NULL,
            jumlah INTEGER NOT NULL,
            FOREIGN KEY (idTransaksi)
              REFERENCES transaksi(idTransaksi)
              ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Map<String, Object?> _produkToMap(Produk produk) {
    return {
      'kode': produk.kode,
      'nama': produk.nama,
      'kategori': produk.kategori,
      'jenis': produk is ProdukMinuman ? 'minuman' : 'makanan',
      'harga': produk.harga,
      'stok': produk.stok,
      'tersedia': produk.tersedia ? 1 : 0,
      'dingin': produk is ProdukMinuman && produk.dingin ? 1 : 0,
      'catatan': produk.catatan,
      'waktuRestockTerakhir':
          produk.waktuRestockTerakhir?.toIso8601String(),
    };
  }

  Future<void> insertProduk(Produk produk) async {
    final db = await database;
    await db.insert(
      'produk',
      _produkToMap(produk),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> updateProduk(Produk produk) async {
    final db = await database;
    final jumlahBerubah = await db.update(
      'produk',
      _produkToMap(produk),
      where: 'kode = ?',
      whereArgs: [produk.kode],
    );
    if (jumlahBerubah == 0) {
      throw StateError('Produk ${produk.kode} tidak ditemukan');
    }
  }

  Future<void> deleteProduk(String kode) async {
    final db = await database;
    final jumlahDihapus = await db.delete(
      'produk',
      where: 'kode = ?',
      whereArgs: [kode],
    );
    if (jumlahDihapus == 0) {
      throw StateError('Produk $kode tidak ditemukan');
    }
  }

  Future<List<Produk>> getAllProduk() async {
    final db = await database;
    final rows = await db.query('produk', orderBy: 'nama COLLATE NOCASE');

    return rows.map((row) {
      final kode = row['kode'] as String;
      final nama = row['nama'] as String;
      final kategori = row['kategori'] as String;
      final jenis = row['jenis'] as String;
      final harga = (row['harga'] as num).toDouble();
      final stok = (row['stok'] as num).toInt();
      final catatan = row['catatan'] as String?;
      final waktuRaw = row['waktuRestockTerakhir'] as String?;
      final waktu = waktuRaw == null ? null : DateTime.tryParse(waktuRaw);

      if (jenis == 'minuman') {
        return ProdukMinuman(
          kode,
          nama,
          kategori,
          harga,
          stok,
          dingin: (row['dingin'] as num).toInt() == 1,
        )
          ..catatan = catatan
          ..waktuRestockTerakhir = waktu;
      }

      return ProdukMakanan(
        kode,
        nama,
        kategori,
        harga,
        stok,
      )
        ..catatan = catatan
        ..waktuRestockTerakhir = waktu;
    }).toList();
  }

  // Satu transaksi SQLite untuk mengurangi stok, menyimpan header transaksi,
  // dan menyimpan seluruh detail transaksi. Jika satu langkah gagal, rollback.
  Future<void> simpanCheckout(Transaksi transaksi) async {
    final db = await database;

    await db.transaction((txn) async {
      for (final item in transaksi.items) {
        final jumlahBerubah = await txn.rawUpdate(
          '''
          UPDATE produk
          SET stok = stok - ?,
              tersedia = CASE WHEN stok - ? > 0 THEN 1 ELSE 0 END
          WHERE kode = ? AND stok >= ?
          ''',
          [
            item.jumlah,
            item.jumlah,
            item.produk.kode,
            item.jumlah,
          ],
        );

        if (jumlahBerubah == 0) {
          throw StokTidakCukupException(
            'Stok ${item.namaSaatTransaksi} berubah atau tidak mencukupi. '
            'Muat ulang katalog lalu coba kembali.',
          );
        }
      }

      await txn.insert('transaksi', {
        'idTransaksi': transaksi.idTransaksi,
        'waktu': transaksi.waktu.toIso8601String(),
        'totalHarga': transaksi.totalHarga,
      });

      for (final item in transaksi.items) {
        await txn.insert('item_transaksi', {
          'idTransaksi': transaksi.idTransaksi,
          'kodeProduk': item.produk.kode,
          'namaSaatTransaksi': item.namaSaatTransaksi,
          'kategoriSaatTransaksi': item.kategoriSaatTransaksi,
          'jenisSaatTransaksi': item.jenisSaatTransaksi,
          'hargaSaatTransaksi': item.hargaSaatTransaksi,
          'jumlah': item.jumlah,
        });
      }
    });
  }

  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await database;
    final headers = await db.query(
      'transaksi',
      orderBy: 'waktu DESC',
    );

    final hasil = <Transaksi>[];

    for (final header in headers) {
      final id = header['idTransaksi'] as String;
      final itemRows = await db.query(
        'item_transaksi',
        where: 'idTransaksi = ?',
        whereArgs: [id],
        orderBy: 'id ASC',
      );

      final items = itemRows.map((row) {
        final jenis = row['jenisSaatTransaksi'] as String;
        final kode = row['kodeProduk'] as String;
        final nama = row['namaSaatTransaksi'] as String;
        final kategori = row['kategoriSaatTransaksi'] as String;
        final harga = (row['hargaSaatTransaksi'] as num).toDouble();

        final Produk produkSnapshot = jenis == 'minuman'
            ? ProdukMinuman(kode, nama, kategori, harga, 0)
            : ProdukMakanan(kode, nama, kategori, harga, 0);

        return ItemTransaksi.dariSnapshot(
          produk: produkSnapshot,
          jumlah: (row['jumlah'] as num).toInt(),
          namaSaatTransaksi: nama,
          kategoriSaatTransaksi: kategori,
          jenisSaatTransaksi: jenis,
          hargaSaatTransaksi: harga,
        );
      }).toList();

      hasil.add(
        Transaksi.dariDatabase(
          id,
          waktu: DateTime.parse(header['waktu'] as String),
          items: items,
        ),
      );
    }

    return hasil;
  }
}
