import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:week9front/create_user_screen.dart';
import 'package:week9front/user_detail_screen.dart'; 
import 'package:week9front/update_user_screen.dart';
import 'package:http/http.dart' as http;

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _UsersPageState();
  }
}

class _UsersPageState extends State<UsersPage> {
  List<dynamic> _users = [];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final response = await http.get(Uri.parse('https://api-crud-v-2.vercel.app/users'));
    if (response.statusCode == 200) {
      setState(() {
        _users = json.decode(response.body);
      });
    }
  }

  Future<void> _delUsers(id, index) async {
    final url = Uri.parse('https://api-crud-v-2.vercel.app/users/');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({'id': id});
    
    final res = await http.delete(url, headers: headers, body: body);
    
    if (res.statusCode == 200 || res.statusCode == 204) {
      setState(() {
        _users.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thannob 5790065'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push( // ใช้ push ปกติ หรือถ้าจะ replace ก็เช็ค logic อีกทีครับ
                  context,
                  MaterialPageRoute(builder: (context) => const CreateUserScreen()),
                ).then((value) => _fetchUsers()); // กลับมาหน้าเดิมแล้วให้ refresh ข้อมูล
              },
              child: const Text('CREATE'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return ListTile(
                  leading: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.2,
                    child: Image.network(
                      user['avatar'],
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.person),
                    ),
                  ),
                  title: Text(user['fname']),
                  subtitle: Text(
                    user['username'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing:Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          _delUsers(user['id'], index);
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('DEL'),
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton(
                        onPressed: () {
                          // Your logic to handle user update, possibly navigating to a user update screen
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => UpdateUserScreen(id: user['id']))); // Assuming CreateUserScreen can handle updates
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.blue,
                        ),
                        child: const Text('EDIT'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
