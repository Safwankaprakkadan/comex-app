import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DataPage extends StatelessWidget {
  final Map<String, String> data;
  const DataPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final idController = TextEditingController(text: data["id"]);
    final nameController = TextEditingController(text: data["name"]);
    final addressController = TextEditingController(text: data["address"]);
    final companyController =
    TextEditingController(text: "${data["designation"]}, ${data["company"]}");
    final emailController = TextEditingController(text: data["email"]);
    final phoneController = TextEditingController(text: data["phone"]);

    return Scaffold(
      appBar: AppBar(title: const Text("Scanned Data")),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: idController, decoration: const InputDecoration(labelText: "ID")),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: addressController, decoration: const InputDecoration(labelText: "Address")),
              TextField(controller: companyController, decoration: const InputDecoration(labelText: "Company")),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context), // go back to scan again
                child: const Text("Scan Another QR"),
              )
            ],
          ),
        ),
      ),
    );
  }
}