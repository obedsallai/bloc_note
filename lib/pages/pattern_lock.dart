import 'package:flutter/material.dart';
import 'package:pattern_lock/pattern_lock.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../models/longpress.dart';

enum LockMode {
  create,
  verify,
}

class PatternLockPage extends StatefulWidget {
  final LockMode mode;

  const PatternLockPage({super.key, required this.mode});

  @override
  State<PatternLockPage> createState() => _PatternLockPageState();
}

class _PatternLockPageState extends State<PatternLockPage> {
  List<int>? _firstPattern;
  String _message = "Dessinez votre schéma";
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == LockMode.create) {
      _message = "Dessinez un nouveau schéma";
    } else {
      _message = "Entrez votre schéma pour déverrouiller";
    }
  }

  Future<void> _onInputComplete(List<int> input) async {
    if (input.length < 4) {
      setState(() {
        _message = "Connectez au moins 4 points";
        _isError = true;
      });
      return;
    }

    if (widget.mode == LockMode.create) {
      await _handleCreateMode(input);
    } else {
      await _handleVerifyMode(input);
    }
  }

  Future<void> _handleCreateMode(List<int> input) async {
    if (_firstPattern == null) {
      _firstPattern = input;
      setState(() {
        _message = "Redessinez pour confirmer";
        _isError = false;
      });
    } else {
      if (listEquals(_firstPattern, input)) {
        final settingsBox = await Hive.openBox('settings');
        await settingsBox.put('pattern_lock', input);
        setState(() {
          _message = "Schéma enregistré !";
          _isError = false;
        });

        // Mettre à jour le modèle pour passer en mode "vue verrouillée"
        context.read<LongPressModel>().updateViewingLocked(true);

        // Naviguer ou afficher un succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mot de passe enregistré avec succès !')),
        );
        Navigator.pop(context, true); // Indiquer le succès
      } else {
        setState(() {
          _message = "Les schémas ne correspondent pas. Réessayez.";
          _isError = true;
          _firstPattern = null; // Recommencer
        });
      }
    }
  }

  Future<void> _handleVerifyMode(List<int> input) async {
    final settingsBox = await Hive.openBox('settings');
    final List<int>? savedPattern = (settingsBox.get('pattern_lock') as List?)?.cast<int>();

    if (savedPattern == null) {
      // Ne devrait pas arriver si la logique dans folders.dart est correcte
      setState(() {
        _message = "Aucun mot de passe défini. Veuillez en créer un.";
        _isError = true;
      });
      return;
    }

    if (listEquals(savedPattern, input)) {
      setState(() {
        _message = "Déverrouillé !";
        _isError = false;
      });
      // Mettre à jour le modèle et naviguer
      context.read<LongPressModel>().updateViewingLocked(true);
      Navigator.pop(context, true); // Indiquer le succès
    } else {
      setState(() {
        _message = "Schéma incorrect. Réessayez.";
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 238, 238),
      appBar: AppBar(
        title: Text(widget.mode == LockMode.create ? "Créer un mot de passe" : "Vérifier le mot de passe"),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 40, bottom: 20),
              child: Center(child: Icon(Icons.lock_outline, size: 40)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _message,
                style: TextStyle(
                  fontFamily: "Times New Roman",
                  fontSize: 16,
                  color: _isError ? Colors.red : Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.height * 0.5,
              child: PatternLock(
                selectedColor: Colors.blue.shade300,
                pointRadius: 8,
                showInput: true,
                dimension: 3,
                relativePadding: 0.7,
                selectThreshold: 25,
                fillPoints: true,
                onInputComplete: (List<int> input) {
                  _onInputComplete(input);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper pour comparer des listes, car `==` ne fonctionne pas sur les listes
bool listEquals<T>(List<T>? a, List<T>? b) {
  if (a == null) return b == null;
  if (b == null || a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}