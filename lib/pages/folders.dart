import 'package:bloc/composants/definir_date_dialog.dart';
import 'package:bloc/pages/pattern_lock.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../models/longpress.dart';
import 'package:animate_do/animate_do.dart';
import '../models/dossier.dart';
import 'package:hive/hive.dart';
import 'package:flutter/cupertino.dart';

class FoldersPage extends StatefulWidget {
  const FoldersPage({super.key});

  @override
  State<FoldersPage> createState() => _FoldersPageState();
}

class _FoldersPageState extends State<FoldersPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Dossier> _dossiers = [];

  // dynamic _selectedRep;
  String _selectedRep = '';

  Dossier? _editingDossier;

  List<String> chemins = [
    "assets/pen.json",
    "assets/planning.json",
    "assets/Thinking.json",
    "assets/search.json",
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // setState(() {
    //   _selectedRep = chemins[0];
    // });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Maintenant context est prêt – initialisez si besoin
    if (_selectedRep.isEmpty) {
      _selectedRep = chemins[0];
      context.read<LongPressModel>().updateSelectedChemin(
        _selectedRep,
      ); // OK ici
    }
    setState(() {
      _dossiers = _loadFolders();
    });
  }

  void _defaireStatus(BuildContext context) {
    if (context.watch<LongPressModel>().deletedNote != null &&
        context.watch<LongPressModel>().deletedNote!)
      context.watch<LongPressModel>().updateDeletedNote(false);
  }

  // void _chargerRep() {
  //   setState(() {
  //     if (representations.isEmpty)
  //       for (var chemin in chemins) {
  //         representations.add(rep(chemin));
  //       }
  //   });
  // }
  List<Dossier> _loadFolders() {
    return Hive.box<Dossier>('dossiers').values.toList();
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
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Veuillez définir un mot de passe avant de continuer à utiliser la fonction de verrouillage",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Times New Roman",
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Annuler",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PatternLockPage(mode: LockMode.create),
                            ),
                          );
                        },
                        child: Text(
                          "Définir un mot de passe",
                          style: TextStyle(color: Colors.blueAccent),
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

  Widget rep({
    required String chemin,
    required BuildContext mediaContext, // Pour MediaQuery local
    required BuildContext stateContext, // Pour setState et Provider (parent)
    bool hasWidth = true,
  }) {
    final size = MediaQuery.of(mediaContext).size;
    final isSelected =
        chemin ==
        Provider.of<LongPressModel>(
          stateContext,
          listen: false,
        ).chemin; // Évitez watch, utilisez of sans listen
    return GestureDetector(
      onTap: () {
        stateContext.read<LongPressModel>().updateSelectedChemin(
          chemin,
        ); // Pas de setState si pas besoin pour _selectedRep
        // Si besoin rafraîchir page : setState(() { _selectedRep = chemin; });
      },
      child: Card(
        child: Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: !hasWidth ? Colors.transparent : Colors.white,
            border: Border.all(
              width: hasWidth ? 1 : 0,
              color: !hasWidth
                  ? Colors.transparent
                  : (isSelected
                        ? Colors.blue
                        : Colors.teal.shade300), // Visuel sélection
            ),
            borderRadius: BorderRadius.only(topRight: Radius.elliptical(6, 10)),
          ),
          child: Lottie.asset(
            chemin,
            width: size.width / 3,
            height: size.height / 6,
          ),
        ),
      ),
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

  void _editDossier(Dossier dossier) async {
    // if (_nouvellTacheController.text.isEmpty) {
    //   _showSnackBar("Veuillez entrer un nom pour la tâche");
    //   return;
    // }

    var dossierBox = Hive.box<Dossier>('dossiers');
    // Rechercher l'index de la tâche dans la boîte
    int? index;
    for (var i = 0; i < dossierBox.length; i++) {
      if (dossierBox.getAt(i)?.id == dossier.id) {
        index = i;
        break;
      }
    }

    if (index == null) {
      _showSnackBar("Dossier non trouvée dans la base de données");
      return;
    }

    Dossier editedDossier = Dossier(
      id: dossier.id,
      nom: _searchController.text,
      chemin: dossier.chemin,
      // Garder l'ancienne heure si aucune nouvelle
    );

    await dossierBox.putAt(index, editedDossier);

    // setState(() {
    //   // Mettre à jour la tâche dans la liste _taches
    //   int listIndex = _taches.indexWhere((t) => t.id == tache.id);
    //   if (listIndex != -1) {
    //     _taches[listIndex] = editedTache;
    //   }
    //   _selectedDate = null;
    //   _selectedTime = null;
    //   _nouvellTacheController.clear();
    // });

    _showSnackBar("Dossier modifié avec succès");
    // loadTask(); // Recharger pour mettre à jour le modèle
    Navigator.pop(context);
  }

  void _deleteFolder(BuildContext context) {
    final dossier = _editingDossier;
    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        // minHeight: MediaQuery.of(context).size.height,
      ),

      showDragHandle: true,
      context: context,
      builder: (modalContext) => SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Confirmation",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Times New Roman",
                    ),
                  ),
                ),

                Text("Le contenu du dossier ${dossier?.nom} sera supprimé."),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      TextButton(onPressed: () {}, child: Text("data")),
                      TextButton(
                        onPressed: () async {
                          final box = Hive.box<Dossier>('dossiers');
                          final Map<dynamic, Dossier> dossiersMap = box.toMap();
                          dynamic keyToDelete;
                          dossiersMap.forEach((key, value) {
                            if (value.id == _editingDossier!.id) {
                              keyToDelete = key;
                            }
                          });

                          if (keyToDelete != null) {
                            await box.delete(keyToDelete);
                            setState(() {
                              _dossiers = _loadFolders();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Dossier "${_editingDossier?.nom}" supprimé.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                          setState(() {
                            _editingDossier = null;
                          });
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Supprimer",
                          style: TextStyle(color: Colors.red),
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

  void _saveFolder(BuildContext stateContext) async {
    if (_searchController.text.isEmpty) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade600,
          content: Text(
            "Le nom de ce dossier est incomplet",
            style: TextStyle(color: Colors.white, fontFamily: "monospace"),
          ),
          behavior: SnackBarBehavior.floating,
          showCloseIcon: true,
          closeIconColor: Colors.white,
          dismissDirection: DismissDirection.endToStart,
          elevation: 5,
        ),
      );
      return;
    }
    print("fonction arrive ici 1");
    final model = stateContext.read<LongPressModel>();

    print('fonction arrive ici 2');

    Dossier folder = Dossier(
      id: (model.getFoldersLength() + 1),
      nom: _searchController.text,
      chemin: model.chemin,
    );
    print('Voici l\'id : ${folder.id}');
    print('Voici le nom : ${folder.nom}');
    print('Voici le chemin : ${folder.chemin}');

    var folderBox = Hive.box<Dossier>('dossiers');
    await folderBox.add(folder);
    _searchController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.brown.shade500,
        content: Text(
          "Dossier enregistré avec succès..",
          style: TextStyle(color: Colors.white, fontFamily: "monospace"),
        ),
      ),
    );
    Navigator.pop(stateContext);
  }

  void _nouveauDossier(BuildContext parentContext) {
    if (_editingDossier != null) _searchController.text = _editingDossier!.nom;
    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        // minHeight: MediaQuery.of(context).size.height,
      ),

      showDragHandle: true,
      context: parentContext,
      builder: (modalContext) => SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Nouveau Dossier",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Times New Roman",
                    ),
                  ),
                ),
                // FadeInUp(
                //   child: Card(
                //     elevation: 8,
                //     child: Padding(
                //       padding: EdgeInsets.only(top: 10),
                //       child: SizedBox(
                //         child: rep(
                //           hasWidth: false,
                //           context.watch<LongPressModel>().chemin.isNotEmpty
                //               ? context.watch<LongPressModel>().chemin
                //               : chemins[0],
                //           context,

                //           //  _selectedRep
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                FadeInUp(
                  child: Card(
                    elevation: 8,
                    child: Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: _editingDossier != null
                          ? SizedBox(
                              child: rep(
                                chemin: _editingDossier!.chemin,
                                mediaContext: modalContext,
                                stateContext: parentContext,
                                hasWidth: false,
                              ),
                            )
                          : SizedBox(
                              child: rep(
                                chemin:
                                    Provider.of<LongPressModel>(
                                      parentContext,
                                      listen: false,
                                    ).chemin.isNotEmpty
                                    ? Provider.of<LongPressModel>(
                                        parentContext,
                                        listen: false,
                                      ).chemin
                                    : chemins[0],
                                mediaContext: modalContext,
                                stateContext: parentContext,
                                hasWidth: false,
                              ),
                            ),
                    ),
                  ),
                ),
                // Padding(
                //   padding: EdgeInsets.all(3),
                //   child: SingleChildScrollView(
                //     scrollDirection: Axis.horizontal,
                //     child: Row(
                //       // Corrigez spacing : utilisez Wrap ou SizedBox
                //       children: chemins
                //           .map(
                //             (chemin) => FadeInUp(
                //               child: Padding(
                //                 // Générez dynamiquement ici
                //                 padding: EdgeInsets.symmetric(
                //                   horizontal: 2.5,
                //                 ), // Espacement manuel
                //                 child: rep(
                //                   chemin,
                //                   context,
                //                   // chemins.indexOf(chemin),
                //                 ), // Passe context local
                //               ),
                //             ),
                //           )
                //           .toList(),
                //     ),
                //   ),
                // ),
                Padding(
                  padding: EdgeInsets.all(3),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: chemins
                          .map(
                            (chemin) => FadeInUp(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2.5),
                                child: rep(
                                  chemin: chemin,
                                  mediaContext: modalContext,
                                  stateContext: parentContext,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: _searchController,
                    // autofocus: true,
                    decoration: InputDecoration(
                      filled: true,
                      hintText: "Rechercher une note...",
                      prefixIcon: const Icon(Icons.search),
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
                          _searchController.clear();
                        },
                      ),
                    ),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    _editingDossier != null
                        ? _editDossier(_editingDossier!)
                        : _saveFolder(parentContext);
                  },
                  child: Text(
                    "Enregistrer le dossier",
                    style: TextStyle(color: Colors.blueAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final longPressModel = context.read<LongPressModel>();
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre
      // backgroundColor: Colors.blue,
      // extendBodyBehindAppBar: false,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(left: 10, top: 70),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Dossier",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: "monospace",
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 5),
                              child: Icon(
                                Icons.arrow_drop_up,
                                color: Colors.teal.shade300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                onTap: () {
                                  final longPressModel = context
                                      .read<LongPressModel>();
                                  longPressModel
                                      .deleteSelectedFolder(); // Réinitialise le dossier sélectionné

                                  // Corrige la logique de _defaireStatus
                                  if (longPressModel.deletedNote == true) {
                                    longPressModel.updateDeletedNote(false);
                                  }

                                  Navigator.pop(
                                    context,
                                  ); // Retourne à la page des notes
                                },
                                leading: Icon(
                                  Icons.library_add_check,
                                  color: Colors.teal.shade400,
                                ),
                                title: Text(
                                  "Toutes les notes",
                                  style: TextStyle(fontFamily: "monospace"),
                                ),
                              ),
                              ListTile(
                                onTap: () {
                                  longPressModel.updateDeletedNote(true);
                                  // _defaireStatus(context);
                                  Navigator.pop(context);
                                },
                                leading: Icon(
                                  Icons.delete,
                                  color: Colors.teal.shade400,
                                ),
                                title: Text(
                                  "Supprimé récemment",
                                  style: TextStyle(fontFamily: "monospace"),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Padding(
                      //   padding: const EdgeInsets.only(top: 15),
                      //   child: InkWell(
                      //     child: Container(
                      //       padding: EdgeInsets.symmetric(
                      //         vertical: 10,
                      //         horizontal: 10,
                      //       ),
                      //       decoration: BoxDecoration(
                      //         color: Colors.white,
                      //         borderRadius: BorderRadius.all(
                      //           Radius.circular(15),
                      //         ),
                      //       ),
                      //       child: ListTile(
                      //         leading: Container(
                      //           decoration: BoxDecoration(
                      //             borderRadius: BorderRadius.all(
                      //               Radius.circular(10),
                      //             ),
                      //           ),
                      //           width: MediaQuery.of(context).size.width / 7,
                      //           height: MediaQuery.of(context).size.height / 2,
                      //           child: Image.asset(
                      //             fit: BoxFit.cover,
                      //             "assets/bloc-img1.jpg",
                      //           ),
                      //         ),
                      //         title: Text(
                      //           "Sans nom",
                      //           style: TextStyle(
                      //             // fontWeight: FontWeight.bold,
                      //             fontFamily: "monospace",
                      //           ),
                      //         ),
                      //         subtitle: Text(
                      //           "15",
                      //           style: TextStyle(color: Colors.grey.shade700),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: InkWell(
                          onTap: () async {
                            final settingsBox = await Hive.openBox('settings');
                            final pattern = settingsBox.get('pattern_lock');

                            final LockMode mode = pattern == null
                                ? LockMode.create
                                : LockMode.verify;

                            // Naviguer et attendre un résultat
                            final success = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PatternLockPage(mode: mode),
                              ),
                            );

                            // Si l'opération a réussi (création ou vérification),
                            // on ferme la page des dossiers.
                            if (success == true) {
                              Navigator.pop(context);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                            ),
                            child: ListTile(
                              leading: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                width: MediaQuery.of(context).size.width / 7,
                                height: MediaQuery.of(context).size.height / 2,
                                child:
                                    // Image.asset(
                                    //   fit: BoxFit.cover,
                                    //   "assets/bloc-img2.jpg",
                                    // ),
                                    Icon(
                                      Icons.lock_rounded,
                                      color: Colors.teal.shade400,
                                    ),
                              ),
                              title: Text(
                                "Vérouillé",
                                style: TextStyle(
                                  // fontWeight: FontWeight.bold,
                                  fontFamily: "monospace",
                                ),
                              ),
                              subtitle: Text(
                                "0",
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_dossiers.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: ListView.builder(
                            itemCount: _dossiers.length,
                            shrinkWrap:
                                true, // Garde true pour nesting dans Column
                            physics:
                                NeverScrollableScrollPhysics(), // Pas de scroll double
                            itemBuilder: (context, idx) {
                              final dossier = _dossiers[idx];
                              return GestureDetector(
                                onLongPressStart: (details) {
                                  final position = RelativeRect.fromLTRB(
                                    details.globalPosition.dx,
                                    details.globalPosition.dy,
                                    details.globalPosition.dx,
                                    details.globalPosition.dy,
                                  );
                                  _showFolderContextMenu(
                                    context,
                                    dossier,
                                    position,
                                  );
                                  setState(() {
                                    _editingDossier = dossier;
                                  });
                                },
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(context, dossier.id);
                                    context
                                        .read<LongPressModel>()
                                        .updateSelectedFolder(dossier);
                                  },
                                  child: Container(
                                    margin: EdgeInsets.all(4),

                                    // Ajoute un Card ou Container pour styling
                                    // margin: EdgeInsets.symmetric(vertical: 5),
                                    child: Row(
                                      children: [
                                        Lottie.asset(
                                          dossier.chemin,
                                          width:
                                              MediaQuery.of(
                                                context,
                                              ).size.width /
                                              5, // Évite infinity
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height /
                                              9,
                                          fit: BoxFit.contain,
                                        ),
                                        // Ajoute plus d'infos comme nom du dossier si besoin
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 20.0,
                                          ),
                                          child: Text(
                                            dossier.nom,
                                            style: TextStyle(
                                              fontFamily: "monospace",
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      // Spacer(),
                      // OutlinedButton(
                      //     onPressed: () {}, child: Text("Nouveau dossier")),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: ElevatedButton(
                    onPressed: () {
                      _nouveauDossier(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Nouveau Dossier",
                      style: TextStyle(fontSize: 16, fontFamily: "monospace"),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // floatingActionButton: Container(
      //   padding: EdgeInsets.only(top: 5, bottom: 5, left: 15, right: 15),
      //   decoration: BoxDecoration(
      //     color: Colors.blueAccent,
      //   ),
      //   child: Text("Nouveau Dossier"),
      // ),
    );
  }

  void _showFolderContextMenu(
    BuildContext context,
    Dossier dossier,
    RelativeRect position,
  ) async {
    final result = await showMenu<String>(
      context: context,
      position: position,
      items: [
        const PopupMenuItem<String>(value: 'rename', child: Text('Renommer')),
        const PopupMenuItem<String>(
          value: 'delete',
          child: Text('Supprimer', style: TextStyle(color: Colors.red)),
        ),
      ],
      elevation: 8.0,
    );

    if (result == null) return;

    if (result == 'rename') {
      // TODO: Implement rename logic
      print("Action de renommage pour ${dossier.nom}");
      _nouveauDossier(context);
    } else if (result == 'delete') {
      // Implement delete logic

      _deleteFolder(context);
    }
  }
}
