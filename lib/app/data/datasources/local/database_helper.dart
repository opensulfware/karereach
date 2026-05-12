import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'package:karereach/app/data/models/consultation.dart';
import 'package:karereach/app/core/constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('karereach.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return await databaseFactory.openDatabase(
        filePath,
        options: OpenDatabaseOptions(version: 1, onCreate: _createDB),
      );
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE consultations (
        id TEXT PRIMARY KEY,
        chief_complaint TEXT NOT NULL,
        patient_age INTEGER NOT NULL,
        patient_sex TEXT NOT NULL,
        duration TEXT NOT NULL,
        symptoms TEXT NOT NULL,
        notes TEXT,
        image_paths TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        risk_level TEXT,
        probable_conditions TEXT,
        next_action TEXT,
        clinical_notes TEXT,
        red_flags TEXT,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');
  }

  /// Insert consultation
  Future<void> insertConsultation(Consultation consultation) async {
    final db = await database;

    await db.insert(
      'consultations',
      _consultationToMap(consultation),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Keep only last 50 consultations
    await _cleanupOldConsultations(db);
  }

  /// Get all consultations
  Future<List<Consultation>> getConsultations() async {
    final db = await database;

    final result = await db.query(
      'consultations',
      orderBy: 'created_at DESC',
      limit: kMaxCachedConsultations,
    );

    return result.map((map) => _consultationFromMap(map)).toList();
  }

  /// Get consultation by ID
  Future<Consultation?> getConsultationById(String id) async {
    final db = await database;

    final result = await db.query(
      'consultations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return _consultationFromMap(result.first);
  }

  /// Update consultation with AI result
  Future<void> updateConsultationWithAI(String id, AIResult aiResult) async {
    final db = await database;

    await db.update(
      'consultations',
      {
        'risk_level': aiResult.riskLevel,
        'probable_conditions': jsonEncode(aiResult.probableConditions),
        'next_action': aiResult.nextAction,
        'clinical_notes': aiResult.clinicalNotes,
        'red_flags': jsonEncode(aiResult.redFlags),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete old consultations (keep only last 50)
  Future<void> _cleanupOldConsultations(Database db) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM consultations',
    );
    final count = result.isNotEmpty ? (result.first['cnt'] as int? ?? 0) : 0;

    if (count > kMaxCachedConsultations) {
      await db.delete(
        'consultations',
        where:
            'id NOT IN (SELECT id FROM consultations ORDER BY created_at DESC LIMIT ?)',
        whereArgs: [kMaxCachedConsultations],
      );
    }
  }

  /// Clear all data
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('consultations');
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  /// Convert Consultation to Map
  Map<String, dynamic> _consultationToMap(Consultation consultation) {
    return {
      'id': consultation.id,
      'chief_complaint': consultation.chiefComplaint,
      'patient_age': consultation.patientAge,
      'patient_sex': consultation.patientSex,
      'duration': consultation.duration,
      'symptoms': jsonEncode(consultation.symptoms),
      'notes': consultation.notes,
      'image_paths': jsonEncode(consultation.imagePaths),
      'created_at': consultation.createdAt.millisecondsSinceEpoch,
      'risk_level': consultation.aiResult?.riskLevel,
      'probable_conditions': consultation.aiResult != null
          ? jsonEncode(consultation.aiResult!.probableConditions)
          : null,
      'next_action': consultation.aiResult?.nextAction,
      'clinical_notes': consultation.aiResult?.clinicalNotes,
      'red_flags': consultation.aiResult != null
          ? jsonEncode(consultation.aiResult!.redFlags)
          : null,
    };
  }

  /// Convert Map to Consultation
  Consultation _consultationFromMap(Map<String, dynamic> map) {
    AIResult? aiResult;
    if (map['risk_level'] != null) {
      aiResult = AIResult(
        riskLevel: map['risk_level'] as String,
        probableConditions: map['probable_conditions'] != null
            ? List<String>.from(
                jsonDecode(map['probable_conditions'] as String),
              )
            : [],
        nextAction: map['next_action'] as String? ?? '',
        clinicalNotes: map['clinical_notes'] as String? ?? '',
        redFlags: map['red_flags'] != null
            ? List<String>.from(jsonDecode(map['red_flags'] as String))
            : [],
      );
    }

    return Consultation(
      id: map['id'] as String,
      chiefComplaint: map['chief_complaint'] as String,
      patientAge: map['patient_age'] as int,
      patientSex: map['patient_sex'] as String,
      duration: map['duration'] as String,
      symptoms: List<String>.from(jsonDecode(map['symptoms'] as String)),
      notes: map['notes'] as String?,
      imagePaths: List<String>.from(jsonDecode(map['image_paths'] as String)),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      aiResult: aiResult,
    );
  }
}
