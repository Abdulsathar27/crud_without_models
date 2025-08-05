import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var studentsBox = Hive.box("Box");
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController classnameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    classnameController.dispose();
    addressController.dispose();
    super.dispose();
  }

  //function for add or update
  void AddOrUpdate({String? key}) {
    if (key != null) {
      final Person = studentsBox.get(key);
      if (Person != null) {
        nameController.text = Person['name'] ?? " ";
        ageController.text = Person['age']?.toString() ?? " ";
        classnameController.text = Person['class'] ?? " ";
        addressController.text = Person['address'] ?? " ";
      }
    } else {
      nameController.clear();
      ageController.clear();
      classnameController.clear();
      addressController.clear();
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 15,
            right: 15,
            top: 15,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Enter Name"),
              ),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: "Enter Age"),
              ),
              TextField(
                controller: classnameController,
                decoration: InputDecoration(labelText: "Enter Class"),
              ),
              TextField(
                controller: addressController,
                decoration: InputDecoration(labelText: "Enter Address"),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text;
                  final age = int.tryParse(ageController.text);
                  final classname = classnameController.text;
                  final address = addressController.text;

                  // validate the textfield
                  if (name.isEmpty || age == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please Enter vaild name and age '),
                      ),
                    );
                    return;
                  }
                  if (key == null) {
                    final newkey = DateTime.now().microsecondsSinceEpoch
                        .toString();
                    studentsBox.put(newkey, {
                      "name": name,
                      "age": age,
                      "class": classname,
                      "address": address,
                    });
                  } else {
                    studentsBox.put(key, {
                      "name": name,
                      "age": age,
                      "class": classname,
                      "address": address,
                    });
                  }
                  Navigator.pop(context);
                },
                child: Text(key == null ? "Add" : "Update"),
              ),
              SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  // For delete Operation
  void deleteOperation(String key) {
    studentsBox.delete(key);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleTextStyle: TextStyle(fontStyle: FontStyle.italic,fontSize: 27),
        title: Text('Students recodes',style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(50)
          )
        ),
        bottom: PreferredSize(preferredSize: Size.fromHeight(10), child: SizedBox()),
      ),
      
      body: ValueListenableBuilder(
        valueListenable: studentsBox.listenable(),
        builder: (context, box, widget) {
          if (box.isEmpty) {
            return const Center(child: Text("No Items added yet."));
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final key = box.keyAt(index).toString();
              final items = box.get(key);
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Material(
                  color: Colors.white,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundImage: AssetImage("assets/image/default.png"),
                      ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Name:${items?["name"] ?? "Unknown"}"),
                          Text("Age:${items?["age"] ?? "Unknown"}"),
                          Text("class:${items?["class"] ?? "Unknown"}"),
                          Text("Address: ${items?["address"] ?? "Unknown"}"),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => AddOrUpdate(key: key),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            onPressed: () => deleteOperation(key),
                            icon: Icon(Icons.delete),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.black,
        onPressed: () => AddOrUpdate(),
        child: Icon(Icons.add),
      ),
    );
  }
}
