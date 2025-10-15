import 'package:bloc/composants/definir_date_dialog.dart';
import 'package:bloc/pages/pattern_lock.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class FoldersPage extends StatefulWidget {
  const FoldersPage({super.key});

  @override
  State<FoldersPage> createState() => _FoldersPageState();
}

class _FoldersPageState extends State<FoldersPage> {
  final TextEditingController _searchController = TextEditingController();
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
                        onPressed: () {},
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
                              builder: (context) => NewPatternLock(),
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

  void _nouveauDossier() {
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
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: SizedBox(
                    child: Lottie.asset(
                      "assets/pen.json",
                      width: MediaQuery.of(context).size.width / 3,
                      height: MediaQuery.of(context).size.height / 10,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(3),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: 5,
                      children: [
                        SizedBox(
                          child: Lottie.asset(
                            "assets/pen.json",
                            width: MediaQuery.of(context).size.width / 3,
                            height: MediaQuery.of(context).size.height / 10,
                          ),
                        ),
                        SizedBox(
                          child: Lottie.asset(
                            "assets/planning.json",
                            width: MediaQuery.of(context).size.width / 3,
                            height: MediaQuery.of(context).size.height / 10,
                          ),
                        ),
                        SizedBox(
                          child: Lottie.asset(
                            "assets/Thinking.json",
                            width: MediaQuery.of(context).size.width / 3,
                            height: MediaQuery.of(context).size.height / 10,
                          ),
                        ),
                        SizedBox(
                          child: Lottie.asset(
                            "assets/search.json",
                            width: MediaQuery.of(context).size.width / 3,
                            height: MediaQuery.of(context).size.height / 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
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
                  onPressed: () {},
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
    return Scaffold(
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
                        child: Card(
                          child: Column(
                            children: [
                              InkWell(
                                child: ListTile(
                                  leading: Icon(Icons.library_add_check),
                                  title: Text(
                                    "Toutes les notes",
                                    style: TextStyle(fontFamily: "monospace"),
                                  ),
                                ),
                              ),
                              InkWell(
                                child: ListTile(
                                  leading: Icon(Icons.delete),
                                  title: Text(
                                    "Supprimé récemment",
                                    style: TextStyle(fontFamily: "monospace"),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: InkWell(
                          child: Card(
                            child: ListTile(
                              leading: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                width: MediaQuery.of(context).size.width / 7,
                                height: MediaQuery.of(context).size.height / 2,
                                child: Image.asset(
                                  fit: BoxFit.cover,
                                  "assets/bloc-img1.jpg",
                                ),
                              ),
                              title: Text(
                                "Sans nom",
                                style: TextStyle(
                                  // fontWeight: FontWeight.bold,
                                  fontFamily: "monospace",
                                ),
                              ),
                              subtitle: Text(
                                "15",
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            _buildModal();
                          },
                          child: Card(
                            child: ListTile(
                              leading: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                width: MediaQuery.of(context).size.width / 7,
                                height: MediaQuery.of(context).size.height / 2,
                                child: Image.asset(
                                  fit: BoxFit.cover,
                                  "assets/bloc-img2.jpg",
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
                      // Spacer(),
                      // OutlinedButton(
                      //     onPressed: () {}, child: Text("Nouveau dossier")),
                    ],
                  ),
                ),
              ),
            ),
            Spacer(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: ElevatedButton(
                    onPressed: () {
                      _nouveauDossier();
                      print("Nouveau dossier créé");
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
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

  Widget representative(String chemin) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: Colors.teal.shade300),
        borderRadius: BorderRadius.only(topRight: Radius.elliptical(6, 10)),
      ),
      child: Lottie.asset(
        "assets/pen.json",
        width: MediaQuery.of(context).size.width / 3,
        height: MediaQuery.of(context).size.height / 10,
      ),
    );
  }
}
