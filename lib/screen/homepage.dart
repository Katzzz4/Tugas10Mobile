import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final tugas = TextEditingController();
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  void _tambahtugas() {
    final user = auth.currentUser;
    if (user != null && tugas.text.isNotEmpty) {
      firestore.collection('user').doc(user.uid).collection('todo').add({
        'tugas': tugas.text,
        'createAt': Timestamp.now(),
        'isCompleted': false,
      });
      tugas.clear();
    }
  }

  void _toggleComplete(DocumentReference docRef, bool currentStatus) {
    docRef.update({'isCompleted': !currentStatus});
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu To-do List'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: auth.signOut, icon: Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('user')
                  .doc(user.uid)
                  .collection('todo')
                  .orderBy('createAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }

                if (!snapshot.hasData) {
                  return Center(child: Text('Data Kosong'));
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final isCompleted = docs[index]['isCompleted'] ?? false;
                    return Card(
                      color: isCompleted ? Colors.green[50] : Colors.white,
                      child: ListTile(
                        leading: Checkbox(
                          value: isCompleted,
                          onChanged: (value) {
                            _toggleComplete(docs[index].reference, isCompleted);
                          },
                          activeColor: Colors.green,
                        ),
                        title: Text(
                          docs[index]['tugas'],
                          style: TextStyle(
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isCompleted ? Colors.grey : Colors.black,
                          ),
                        ),
                        trailing: IconButton(
                          onPressed: docs[index].reference.delete,
                          icon: Icon(Icons.delete),
                          color: Colors.red,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.all(25),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: tugas,
                    decoration: InputDecoration(
                      labelText: 'Masukan Tugas Baru',
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.teal, width: 2),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  onPressed: _tambahtugas,
                  icon: Icon(Icons.add_circle),
                  color: Colors.teal,
                  iconSize: 40,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}