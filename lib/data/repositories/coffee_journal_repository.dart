import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/coffee_journal_entry.dart';
import '../local/coffee_journal_database.dart';

class CoffeeJournalRepository {
  CoffeeJournalRepository(this._database, this._prefs);

  final CoffeeJournalDatabase _database;
  final SharedPreferences _prefs;
  static const _legacyWebStorageKey = 'coffee_journal_entries_web';

  Future<List<CoffeeJournalEntry>> fetchAllEntries(String username) async {
    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty) {
      return const [];
    }

    if (kIsWeb) {
      await _migrateLegacyWebEntries(normalizedUsername);
      final entries = _readWebEntries(normalizedUsername);
      entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return entries;
    }

    final db = await _database.database;
    await _claimLegacyNativeEntries(db, normalizedUsername);
    final rows = await db.query(
      'coffee_journal_entries',
      where: 'owner_username = ?',
      whereArgs: [normalizedUsername],
      orderBy: 'updated_at DESC',
    );

    return rows.map(CoffeeJournalEntry.fromMap).toList();
  }

  Future<List<CoffeeJournalEntry>> fetchEntriesForCoffee(
    String username,
    String coffeeId,
  ) async {
    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty) {
      return const [];
    }

    if (kIsWeb) {
      await _migrateLegacyWebEntries(normalizedUsername);
      final entries = _readWebEntries(normalizedUsername)
          .where((entry) => entry.coffeeId == coffeeId)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return entries;
    }

    final db = await _database.database;
    await _claimLegacyNativeEntries(db, normalizedUsername);
    final rows = await db.query(
      'coffee_journal_entries',
      where: 'owner_username = ? AND coffee_id = ?',
      whereArgs: [normalizedUsername, coffeeId],
      orderBy: 'updated_at DESC',
    );

    return rows.map(CoffeeJournalEntry.fromMap).toList();
  }

  Future<int> insertEntry(CoffeeJournalEntry entry) async {
    if (kIsWeb) {
      final entries = _readWebEntries(entry.ownerUsername);
      final nextId = entries.isEmpty
          ? 1
          : entries
                  .map((item) => item.id ?? 0)
                  .reduce((value, element) => value > element ? value : element) +
              1;
      entries.add(entry.copyWith(id: nextId));
      await _writeWebEntries(entry.ownerUsername, entries);
      return nextId;
    }

    final db = await _database.database;
    return db.insert('coffee_journal_entries', entry.toMap());
  }

  Future<void> updateEntry(CoffeeJournalEntry entry) async {
    if (kIsWeb) {
      final entries = _readWebEntries(entry.ownerUsername);
      final index = entries.indexWhere((item) => item.id == entry.id);
      if (index == -1) {
        return;
      }
      entries[index] = entry;
      await _writeWebEntries(entry.ownerUsername, entries);
      return;
    }

    final db = await _database.database;
    await db.update(
      'coffee_journal_entries',
      entry.toMap(),
      where: 'id = ? AND owner_username = ?',
      whereArgs: [entry.id, entry.ownerUsername],
    );
  }

  Future<void> deleteEntry(String username, int id) async {
    final normalizedUsername = username.trim();
    if (kIsWeb) {
      final entries = _readWebEntries(normalizedUsername)
        ..removeWhere((entry) => entry.id == id);
      await _writeWebEntries(normalizedUsername, entries);
      return;
    }

    final db = await _database.database;
    await db.delete(
      'coffee_journal_entries',
      where: 'id = ? AND owner_username = ?',
      whereArgs: [id, normalizedUsername],
    );
  }

  List<CoffeeJournalEntry> _readWebEntries(String username) {
    final rawEntries = _prefs.getStringList(_webStorageKey(username)) ?? const [];

    return rawEntries.map((item) {
      final decoded = jsonDecode(item);
      return CoffeeJournalEntry.fromMap(
        Map<String, Object?>.from(decoded as Map),
      );
    }).toList();
  }

  Future<void> _writeWebEntries(
    String username,
    List<CoffeeJournalEntry> entries,
  ) {
    return _prefs.setStringList(
      _webStorageKey(username),
      entries.map((entry) => jsonEncode(entry.toMap())).toList(),
    );
  }

  String _webStorageKey(String username) {
    return 'coffee_journal_entries_web_${username.trim()}';
  }

  Future<void> _migrateLegacyWebEntries(String username) async {
    final userKey = _webStorageKey(username);
    if ((_prefs.getStringList(userKey) ?? const []).isNotEmpty) {
      return;
    }

    final legacyEntries = _prefs.getStringList(_legacyWebStorageKey) ?? const [];
    if (legacyEntries.isEmpty) {
      return;
    }

    final migrated = legacyEntries.map((item) {
      final decoded = jsonDecode(item);
      final map = Map<String, Object?>.from(decoded as Map);
      map['owner_username'] = username;
      return jsonEncode(map);
    }).toList();

    await _prefs.setStringList(userKey, migrated);
    await _prefs.remove(_legacyWebStorageKey);
  }

  Future<void> _claimLegacyNativeEntries(Database db, String username) async {
    final ownedRows = await db.query(
      'coffee_journal_entries',
      columns: const ['id'],
      where: 'owner_username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (ownedRows.isNotEmpty) {
      return;
    }

    await db.update(
      'coffee_journal_entries',
      {'owner_username': username},
      where: "owner_username = ''",
    );
  }
}
