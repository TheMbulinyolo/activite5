import 'package:activite1/modele/Redacteurs.dart';
import 'package:flutter/material.dart';
import 'package:activite1/modele/DatabaseManager.dart';
class MonApp extends StatelessWidget {
  const MonApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Gestion des redacteurs",
      home: const PageAccueil(),
    );
  }
}

class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des redacteurs'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 243, 57, 178),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      
      body: RedacteurInterface()
    );
  }
}

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  List<Redacteur> redacteurs_list = [] ;

  @override
  void initState(){
    super.initState();
    _loadRedacteurs();
  }

  void _editRedacteur(BuildContext context, Redacteur redacteur, int index) {
    TextEditingController nomController = TextEditingController(text: redacteur.nom);
    TextEditingController prenomController = TextEditingController(text: redacteur.prenom);
    TextEditingController emailController = TextEditingController(text: redacteur.email);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Modifier rédacteur"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Nom",
                    border: OutlineInputBorder(),
                  ),
                  controller: nomController,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Prénom",
                    border: OutlineInputBorder(),
                  ),
                  controller: prenomController,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                  controller: emailController,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Annuler"),
            ),
            TextButton(
              onPressed: () async {
                Redacteur updated = Redacteur(
                  id: redacteur.id,
                  nom: nomController.text,
                  prenom: prenomController.text,
                  email: emailController.text,
                );

                await DatabaseManager.instance.updateRedacteur(updated);
                setState(() {
                  redacteurs_list[index] = updated;
                });

                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Rédacteur modifié !")),
                );
              },
              child: const Text("Sauvegarder"),
            ),
          ],
        );
      },
    );
  }


  Future<void> _loadRedacteurs () async {
    List<Redacteur> redacteurs = await DatabaseManager.instance.getAllRedacteurss();
    setState(() {
      redacteurs_list = redacteurs ;
    });
  }
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          TextField(
            decoration: InputDecoration(
              labelText: "Nom du redacteur",
              hintText: "Entrez le nom du redacteur",
              border: OutlineInputBorder()
            ),
            controller: nomController,
          ),
          SizedBox(height: 10,),
          TextField(
            decoration: InputDecoration(
              labelText: "Prenom du redacteur",
              hintText: "Entrez le prenom du redacteur",
              border: OutlineInputBorder()
            ),
            controller: prenomController,
          ),
          SizedBox(height: 10,),
          TextField(
            decoration: InputDecoration(
              labelText: "Email du redacteur",
              hintText: "Entrez l'adresse mail du redacteur",
              border: OutlineInputBorder()
            ),
            controller: emailController,
          ),
          SizedBox(height: 10,),
          ElevatedButton.icon(
            onPressed: () async {
            Redacteur redacteur = Redacteur.sansId(
              nom: nomController.text, 
              prenom: prenomController.text, 
              email: emailController.text
            );

            await DatabaseManager.instance.insertRedacteur(redacteur);

            setState(() {
              redacteurs_list.add(redacteur); // <-- Ajoute le nouveau rédacteur à la liste
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Rédacteur ajouté")),
            );

            nomController.clear();
            prenomController.clear();
            emailController.clear();
          },

            label: const Text("Ajouter un redacteur"),
            icon: Icon(Icons.add),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 243, 57, 178),
              foregroundColor: Colors.white,
              minimumSize: const Size(400, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4)
              )
            ),
          ),
          Expanded(
            child:ListView.builder(
              itemCount: redacteurs_list.length,
              itemBuilder: (context, index) {
                final redacteur = redacteurs_list[index];
                return ListTile(
                  title: Text('${redacteur.nom} ${redacteur.prenom}'),
                  subtitle: Text('${redacteur.email}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () async {
                          await DatabaseManager.instance.deleteRedacteur(redacteur.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("redacteur ${redacteur.nom} supprimé"))
                          );
                          setState(() {
                            redacteurs_list.removeAt(index);
                          });
                        }, 
                        icon: Icon(Icons.delete, color: Colors.red,)
                      ),
                      IconButton(
                        onPressed: () {
                          _editRedacteur(context, redacteur, index);
                        } , 
                        icon: Icon(Icons.edit)
                      )]
                  ),
                );
              },
            )
          )
        ],
      ),
    );
  }
}


void main() {
  runApp(const MonApp());
}
