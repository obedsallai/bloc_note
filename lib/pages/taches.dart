import 'package:animate_do/animate_do.dart';
import 'package:bloc/models/longpress.dart';
import 'package:bloc/models/tache.dart';
import 'package:bloc/pages/folders.dart';
import 'package:bloc/pages/new_note.dart';
import 'package:bloc/pages/rechercher_tache.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:scroll_date_picker/scroll_date_picker.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:hive/hive.dart';

import 'package:provider/provider.dart';

class TachesPage extends StatefulWidget {
  const TachesPage({super.key});

  @override
  State<TachesPage> createState() => _TachesPageState();
}

class _TachesPageState extends State<TachesPage> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _nouvellTacheController = TextEditingController();
  List<Tache> _taches = [];

  @override
  void initState() {
    super.initState();
    loadTask();

    // bool restart = context.watch<LongPressModel>().restart;
    // if (restart) {
    //   loadTask();
    //   context.read<LongPressModel>().updateRestart(false);
    // }
  }

  // je dois revoir si la fonction dispose fonctionne réellement.
  @override
  void dispose() {
    context.watch<LongPressModel>().updateLongPress(false);
    super.dispose();
  }

  void _choisirDate() async {
    // Ouvre le modal pour sélectionner la date
    await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        minHeight: MediaQuery.of(context).size.height / 5,
      ),
      showDragHandle: true,
      context: context,
      builder: (context) => Flexible(
        child: SingleChildScrollView(
          child: Card(
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.cancel),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text("Choisir une date"),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 250,
                    child: ScrollDatePicker(
                      selectedDate: DateTime.now(),
                      locale: Locale('en'),
                      onDateTimeChanged: (DateTime value) {
                        setState(() {
                          _selectedDate = value;
                        });
                      },
                      options: DatePickerOptions(),
                      scrollViewOptions: DatePickerScrollViewOptions(),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: TextButton(
                      onPressed: () async {
                        // Ferme le modal de sélection de date
                        Navigator.pop(context);
                        // Ouvre le sélecteur d'heure
                        final TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );

                        if (pickedTime != null) {
                          setState(() {
                            _selectedTime = pickedTime;
                          });
                          // Retour au modal initial pour confirmation
                          _buildModal();
                        } else {
                          _showSnackBar("Sélection de l'heure annulée");
                        }
                      },
                      child: Text(
                        "Suivant",
                        style: TextStyle(color: Colors.blueAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void saveTask() async {
    if (_nouvellTacheController.text.isEmpty) {
      _showSnackBar("Veuillez entrer un nom pour la tâche");
      return;
    }

    Tache tache = Tache(
      id: _taches.length + 1,
      nom: _nouvellTacheController.text,
      termine: false,
      date: _selectedDate,
      heure: _selectedTime,
    );

    print(" Voici le type de selectedDate : ${_selectedDate.runtimeType}");
    print(" Voici le type de selectedTime : ${_selectedTime.runtimeType}");

    var taskBox = Hive.box<Tache>('taches');
    await taskBox.add(tache);

    setState(() {
      _taches.add(tache);
      _selectedDate = null;
      _selectedTime = null;
    });
    _nouvellTacheController.clear();
    _showSnackBar("Tâche enregistrée avec succès");
  }

  void editTask(Tache tache) async {
    if (_nouvellTacheController.text.isEmpty) {
      _showSnackBar("Veuillez entrer un nom pour la tâche");
      return;
    }

    var taskBox = Hive.box<Tache>('taches');
    // Rechercher l'index de la tâche dans la boîte
    int? index;
    for (var i = 0; i < taskBox.length; i++) {
      if (taskBox.getAt(i)?.id == tache.id) {
        index = i;
        break;
      }
    }

    if (index == null) {
      _showSnackBar("Tâche non trouvée dans la base de données");
      return;
    }

    Tache editedTache = Tache(
      id: tache.id,
      nom: _nouvellTacheController.text,
      termine: false, // Conserver l'état actuel de termine
      date:
          _selectedDate ??
          tache.date, // Garder l'ancienne date si aucune nouvelle
      heure:
          _selectedTime ??
          tache.heure, // Garder l'ancienne heure si aucune nouvelle
    );

    await taskBox.putAt(index, editedTache);

    setState(() {
      // Mettre à jour la tâche dans la liste _taches
      int listIndex = _taches.indexWhere((t) => t.id == tache.id);
      if (listIndex != -1) {
        _taches[listIndex] = editedTache;
      }
      _selectedDate = null;
      _selectedTime = null;
      _nouvellTacheController.clear();
    });

    _showSnackBar("Tâche modifiée avec succès");
    loadTask(); // Recharger pour mettre à jour le modèle
  }

  void _buildModal() {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        minHeight: MediaQuery.of(context).size.height / 5,
      ),
      showDragHandle: true,
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.cancel),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Text(
                          "Nouvelle Tâche",
                          style: TextStyle(fontFamily: "monospace"),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: _nouvellTacheController,
                    decoration: InputDecoration(
                      labelStyle: TextStyle(fontFamily: "monospace"),
                      filled: true,
                      hintText: "Entrez votre tâche",
                      prefixIcon: const Icon(Icons.add_task),
                      prefixIconColor: Colors.teal.shade200,
                      hintStyle: TextStyle(color: Colors.teal.shade200),
                      fillColor: Colors.grey.shade200,
                      border: const OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          color: Colors.grey.shade400,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            _choisirDate();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(CupertinoIcons.timer),
                              _selectedDate != null
                                  ? Text(
                                      "${_selectedDate?.day}/${_selectedDate?.month}/${_selectedDate?.year} : ${_selectedTime?.hour}:${_selectedTime?.minute}",
                                    )
                                  : Text(
                                      "Ajouter un rappel",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "monospace",
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          saveTask();
                        },
                        child: Text(
                          "Enregistrer",
                          style: TextStyle(
                            color: Colors.blueAccent,
                            fontFamily: "monospace",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _lancerBottomSheet(Tache tache) {
    _nouvellTacheController.text = tache.nom;
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        minHeight: MediaQuery.of(context).size.height / 5,
      ),
      showDragHandle: true,
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.cancel),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Text(
                          "Modifier Tâche",
                          style: TextStyle(
                            fontFamily: "monospace",
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: _nouvellTacheController,
                    decoration: InputDecoration(
                      filled: true,
                      hintText: "Entrez votre tâche",
                      prefixIcon: const Icon(Icons.add_task),
                      prefixIconColor: Colors.teal.shade200,
                      hintStyle: TextStyle(
                        color: Colors.teal.shade200,
                        fontFamily: "monospace",
                      ),
                      fillColor: Colors.grey.shade200,
                      border: const OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          color: Colors.grey.shade400,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            _choisirDate();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(CupertinoIcons.timer),
                              tache.date == null
                                  ? Text(
                                      "Ajouter un rappel",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "monospace",
                                      ),
                                    )
                                  : Text(
                                      "${tache.date?.day}/${tache.date?.month}/${tache.date?.year} : ${tache.heure?.hour}:${tache.heure?.minute}",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "monospace",
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          editTask(tache);
                        },
                        child: Text(
                          "Modifier",
                          style: TextStyle(
                            color: Colors.blueAccent,
                            fontFamily: "monospace",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _changeStatus(Tache tache) async {
    var taskBox = Hive.box<Tache>('taches');
    int? index;
    for (var i = 0; i < taskBox.length; i++) {
      if (taskBox.getAt(i)?.id == tache.id) {
        index = i;
        break;
      }
    }

    if (index == null) {
      _showSnackBar("Tâche non trouvée");
      return;
    }

    Tache editedTache = Tache(
      id: tache.id,
      nom: tache.nom,
      termine: !tache.termine,
      date: tache.date,
      heure: tache.heure,
    );

    await taskBox.putAt(index, editedTache);
    loadTask();
  }

  Widget _buildTacheList(List<Tache> taches, bool isTermineList) {
    final longPressModel = context.watch<LongPressModel>();

    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: taches.length,
      itemBuilder: (context, idx) {
        final tache = taches[idx];
        final isSelected = longPressModel.isSelected(tache);

        return GestureDetector(
          onLongPress: () {
            if (!longPressModel.longPress) {
              longPressModel.updateLongPress(true);
            }
            //  ajouter ou retirer une tâche
            // dans la liste avec la variable de provider.
            longPressModel.toggleSelection(tache);
            // changer l'état  de la variable pour  retirer toutes les cases à cocher.
            if (longPressModel.selectedItemsCount == 0) {
              longPressModel.updateLongPress(false);
            }
          },
          onTap: () {
            if (longPressModel.longPress) {
              longPressModel.toggleSelection(tache);
              // } else if (isTermineList) {
              //   _changeStatus(tache); // Permet de décocher une tâche terminée
            } else {
              _lancerBottomSheet(tache);
            }
            if (longPressModel.selectedItemsCount == 0) {
              longPressModel.updateLongPress(false);
            }
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.teal.withOpacity(0.3)
                  : (isTermineList ? Colors.teal.shade50 : null),
              borderRadius: BorderRadius.all(Radius.circular(15)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 2.2,
                  offset: Offset(1, 3),
                  blurStyle: BlurStyle.outer,
                  spreadRadius: 5,
                ),
              ],
            ),

            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        if (isTermineList)
                          Icon(
                            Icons.check_circle,
                            size: 25,
                            color: Colors.grey.shade400,
                          )
                        else
                          InkWell(
                            onTap: () {
                              if (!longPressModel.longPress) {
                                _changeStatus(tache);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 1,
                                  color: Colors.teal.shade600,
                                ),
                              ),
                              child: SizedBox.shrink(),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 10,
                            top: 8,
                            bottom: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tache.nom,
                                style: TextStyle(
                                  decoration: isTermineList
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontFamily: "monospace",
                                  fontWeight: !isTermineList
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                              if (tache.date != null)
                                Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Text(
                                    "${tache.date?.day}/${tache.date?.month}/${tache.date?.year} ${tache.heure?.format(context) ?? ''}",
                                    style: TextStyle(
                                      fontFamily: "monospace",
                                      fontSize: 12,
                                      decoration: isTermineList
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Spacer(),
                        if (longPressModel.longPress)
                          Checkbox(
                            value: longPressModel.allItemsSelected
                                ? true
                                : isSelected,
                            onChanged: (bool? value) {
                              longPressModel.toggleSelection(tache);
                            },
                            activeColor: Colors.teal.shade400,
                            checkColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.blueAccent,
        content: Text(message, style: TextStyle(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void loadTask() {
    var taskBox = Hive.box<Tache>('taches');
    setState(() {
      _taches = taskBox.values.toList();
      // Informe le modèle de la liste complète des tâches
      context.read<LongPressModel>().setAllItems(_taches);
    });
  }

  @override
  Widget build(BuildContext context) {
    // final _tachesATerminer = _taches.where((t) => t.termine == false).toList();
    // final _tachesTermine = _taches.where((t) => t.termine == true).toList();

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () => _buildModal(),
        child: Icon(Icons.add, color: Colors.blueAccent),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Tache>('taches').listenable(),
        builder: (context, Box<Tache> box, _) {
          final taches = box.values.toList();
          final _tachesATerminer = taches.where((t) => !t.termine).toList();
          final _tachesTermine = taches.where((t) => t.termine).toList();

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 20, left: 10),
                  child: Text(
                    "Tâches",
                    style: TextStyle(fontSize: 20, fontFamily: "monospace"),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(10),
                  child: InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RechercherTache(taches: _taches),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 10,
                        ),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          border: Border.all(width: 0.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.search_sharp,
                                color: Colors.teal.shade200,
                              ),
                            ),
                            Text(
                              "Rechercher",
                              style: TextStyle(
                                color: Colors.teal.shade200,
                                fontFamily: "monospace",
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_tachesATerminer.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 10, left: 10),
                    child: Text(
                      "À Terminer",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontFamily: "monospace",
                      ),
                    ),
                  ),
                if (_tachesATerminer.isEmpty && _tachesTermine.isEmpty)
                  Center(
                    widthFactor: MediaQuery.of(context).size.width / 2,
                    child: Column(
                      children: [
                        Lottie.asset("assets/planning.json"),
                        Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            "Pas de tâche enregistrée",
                            style: TextStyle(
                              fontFamily: "monospace",
                              color: Colors.teal.shade500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _buildTacheList(_tachesATerminer, false),
                if (_tachesTermine.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 10, bottom: 10, left: 10),
                    child: Text(
                      "Terminé",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontFamily: "monospace",
                      ),
                    ),
                  ),
                _buildTacheList(_tachesTermine, true),
              ],
            ),
          );
        },
      ),
    );
  }
}
