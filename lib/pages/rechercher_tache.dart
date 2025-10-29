import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:local_hero/local_hero.dart';
import '../models/tache.dart';
import 'taches.dart';
import 'package:animate_do/animate_do.dart';
import 'package:scroll_date_picker/scroll_date_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:hive/hive.dart';

class RechercherTache extends StatefulWidget {
  const RechercherTache({super.key, required this.taches});

  final List<Tache> taches;
  @override
  State<RechercherTache> createState() => _RechercherTacheState();
}

class _RechercherTacheState extends State<RechercherTache> {
  final TextEditingController _nouvellTacheController = TextEditingController();
  List<Tache> _tachesFiltrees = [];
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  void filtrerTaches(String value) {
    setState(() {
      _tachesFiltrees = widget.taches
          .where(
            (t) =>
                t.nom.toLowerCase().contains(value.toLowerCase()) ||
                t.date.toString().toLowerCase().contains(value.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _nouvellTacheController.dispose();
    super.dispose();
  }

  // Widget _buildTacheATerminer(Tache tache) {
  //   return Card(
  //     child: Padding(
  //       padding: const EdgeInsets.only(left: 10),
  //       child: Container(
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.start,
  //           children: [
  //             InkWell(
  //               onTap: () {
  //                 setState(() {
  //                   tache.termine = true;
  //                 });
  //               },
  //               child: Container(
  //                 padding: EdgeInsets.all(10),
  //                 decoration: BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   border: Border.all(width: 1),
  //                 ),
  //                 child: tache.termine == true
  //                     ? ElasticIn(
  //                         duration: Duration(milliseconds: 2000),

  //                         child: Icon(Icons.check, size: 11),
  //                       )
  //                     : SizedBox.shrink(),
  //               ),
  //             ),

  //             Padding(
  //               padding: const EdgeInsets.only(left: 10, top: 8),
  //               child: Column(
  //                 children: [
  //                   Text(
  //                     tache.nom,
  //                     style: TextStyle(
  //                       decoration: tache.termine
  //                           ? TextDecoration.lineThrough
  //                           : null,
  //                       fontFamily: "monospace",
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                   Padding(
  //                     padding: EdgeInsets.only(top: 2),
  //                     child: Text(
  //                       tache.date != null
  //                           ? "${tache.date?.day}/${tache.date?.month}/${tache.date?.year} ${tache.heure?.format(context)}  "
  //                           : "",
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildTacheTermine(Tache tache) {
  //   return Card(
  //     child: Padding(
  //       padding: const EdgeInsets.only(left: 10),
  //       child: Container(
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.start,
  //           children: [
  //             InkWell(
  //               onTap: () {
  //                 setState(() {
  //                   tache.termine = true;
  //                 });
  //               },
  //               child: Container(
  //                 padding: EdgeInsets.all(10),
  //                 decoration: BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   border: Border.all(width: 1),
  //                 ),
  //                 child: tache.termine == true
  //                     ? ElasticIn(
  //                         duration: Duration(milliseconds: 2000),

  //                         child: Icon(Icons.check, size: 11),
  //                       )
  //                     : SizedBox.shrink(),
  //               ),
  //             ),

  //             Padding(
  //               padding: const EdgeInsets.only(left: 10, top: 8),
  //               child: Column(
  //                 children: [
  //                   Text(
  //                     tache.nom,
  //                     style: TextStyle(decoration: TextDecoration.lineThrough),
  //                   ),
  //                   Padding(
  //                     padding: EdgeInsets.only(top: 2),
  //                     child: Text(
  //                       tache.date != null
  //                           ? "${tache.date?.day}/${tache.date?.month}/${tache.date?.year} ${tache.heure?.format(context)}  "
  //                           : "",
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildTache(Tache tache) {
    return InkWell(
      onTap: () {
        _lancerBottomSheet(tache);
      },
      child: Card(
        color: tache.termine == true ? Colors.teal.shade300 : Colors.white,
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    tache.termine = true;
                  });
                },
                child: tache.termine
                    ? Tada(
                        // infinite: true,
                        animate: true,
                        duration: Duration(milliseconds: 2000),

                        child: Icon(
                          Icons.check_circle,
                          size: 25,
                          color: Colors.grey.shade400,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10, top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tache.nom,
                      style: TextStyle(
                        decoration: tache.termine
                            ? TextDecoration.lineThrough
                            : null,
                        fontFamily: "monospace",
                        fontWeight: tache.termine ? null : FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          tache.date != null
                              ? Padding(
                                  padding: EdgeInsets.only(right: 3),
                                  child: Icon(CupertinoIcons.timer, size: 20),
                                )
                              : SizedBox.shrink(),
                          Text(
                            tache.date != null
                                ? "${tache.date?.day}/${tache.date?.month}/${tache.date?.year} ${tache.heure?.format(context)}"
                                : "",
                            style: TextStyle(fontFamily: "monospace"),
                          ),
                        ],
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
                                      tache.date.toString(),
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
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void saveTask() {
    if (_nouvellTacheController.text.isEmpty) {
      _showSnackBar("Veuillez entrer un nom pour la tâche");
      return;
    }

    Tache tache = Tache(
      id: widget.taches.length + 1,
      nom: _nouvellTacheController.text,
      termine: false,
      date: _selectedDate,
      heure: _selectedTime,
    );

    setState(() {
      widget.taches.add(tache);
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
      termine: tache.termine, // Conserver l'état actuel de termine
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
      int listIndex = widget.taches.indexWhere((t) => t.id == tache.id);
      if (listIndex != -1) {
        widget.taches[listIndex] = editedTache;
      }
      _selectedDate = null;
      _selectedTime = null;
      _nouvellTacheController.clear();
    });

    _showSnackBar("Tâche modifiée avec succès");
  }

  Widget buildResult() {
    return Container(
      child: ListView.builder(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: _tachesFiltrees.length,
        itemBuilder: (context, idx) {
          final tache = _tachesFiltrees[idx];
          return _buildTache(tache);
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tachesFiltrees = widget.taches;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(
          255,
          245,
          238,
          238,
        ), // Fond blanc propre

        title:
            // Hero(
            //   tag: 'RechercherTache',
            //   child:
            TextField(
              controller: _nouvellTacheController,
              decoration: InputDecoration(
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
                suffixIcon: IconButton(
                  icon: const Icon(Icons.cancel_sharp),
                  color: Colors.teal.shade200,
                  onPressed: () {
                    _nouvellTacheController.clear();
                    filtrerTaches('');
                  },
                ),
              ),
              onChanged: (value) {
                filtrerTaches(value);
              },
            ),
        // ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(8.0),
        child: buildResult(),
      ),
    );
  }
}
