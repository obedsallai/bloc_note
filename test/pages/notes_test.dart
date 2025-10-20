import 'dart:io';

import 'package:bloc/models/dossier.dart';
import 'package:bloc/models/longpress.dart';
import 'package:bloc/models/note.dart';
import 'package:bloc/models/time_of_day_adapter.dart';
import 'package:bloc/pages/notes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// Une fonction d'assistance pour créer la NotePage avec tous les providers nécessaires
Widget createNotePage() {
  return ChangeNotifierProvider(
    create: (context) => LongPressModel(),
    child: const MaterialApp(
      home: NotePage(),
    ),
  );
}

void main() {
  // Indispensable pour mocker les platform channels
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    // Créer un répertoire temporaire pour les tests Hive
    tempDir = await Directory.systemTemp.createTemp('hive_test');

    // Mocker le platform channel pour path_provider que Hive utilise en interne
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'getApplicationDocumentsDirectory') {
          return tempDir.path;
        }
        return null;
      },
    );

    // Initialiser Hive. Il utilisera maintenant le répertoire temporaire.
    await Hive.initFlutter();
    
    // Enregistrer les adaptateurs.
    if (!Hive.isAdapterRegistered(NoteAdapter().typeId)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isAdapterRegistered(DossierAdapter().typeId)) {
      Hive.registerAdapter(DossierAdapter());
    }
    if (!Hive.isAdapterRegistered(TimeOfDayAdapter().typeId)) {
      Hive.registerAdapter(TimeOfDayAdapter());
    }
    
    // Ouvrir les box nécessaires pour la page
    await Hive.openBox<Note>('notes');
    await Hive.openBox<Dossier>('dossiers');
  });

  tearDownAll(() async {
    await Hive.close();
    // Nettoyer le répertoire temporaire
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  // Nettoyer les box après chaque test pour garantir l'isolation
  tearDown(() async {
    await Hive.box<Note>('notes').clear();
    await Hive.box<Dossier>('dossiers').clear();
  });

  testWidgets('NotePage se construit sans erreur et affiche le bouton d\'ajout', (WidgetTester tester) async {
    await tester.pumpWidget(createNotePage());
    expect(find.byType(NotePage), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('Affiche un message lorsque la base de données de notes est vide', (WidgetTester tester) async {
    await tester.pumpWidget(createNotePage());
    await tester.pumpAndSettle();
    expect(find.text("Créer votre première note"), findsOneWidget);
  });
}