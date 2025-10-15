import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
part 'tache.g.dart';

@HiveType(typeId: 0)
class   Tache {
  @HiveField(0)
  int id;
  @HiveField(1)
  final String nom;
  @HiveField(2)
  DateTime? date;
  @HiveField(3)
  TimeOfDay? heure;
  @HiveField(4)
  bool termine;
  Tache({
    required this.nom,
    this.date,
    required this.id,
    this.heure,
    required this.termine,
  });
}

// ///////////////////////////
// ///Enregistrer un modèle dans Hive
// ///
// ///

// // Ouvre la boîte
// var userBox = Hive.box<User>('users');

// // Créer un nouvel utilisateur
// var user = User(name: 'Alice', age: 25);

// // Enregistrer l'utilisateur dans la boîte avec une clé
// await userBox.put('user1', user);

// // Alternative : Ajouter sans spécifier de clé (Hive génère un index)
// await userBox.add(user);


// //////////////////////////////////
// ///Lire un modèle depuis Hive
// ///
// ///
// // Ouvre la boîte
// var userBox = Hive.box<User>('users');

// // Récupérer un utilisateur par clé
// User? user = userBox.get('user1');
// if (user != null) {
//   print('Nom: ${user.name}, Âge: ${user.age}');
// }


// ////////////////////////
// /// Mettre à jour

// // Récupérer tous les utilisateurs
// List<User> allUsers = userBox.values.toList();
// allUsers.forEach((user) => print('Nom: ${user.name}, Âge: ${user.age}'));

// user.name = 'Alice Modifiée';
// await userBox.put('user1', user); // Met à jour l'utilisateur


// ///////////////////////////////////
// ///supprimer

// await userBox.delete('user1'); // Supprime l'utilisateur avec la clé 'user1'