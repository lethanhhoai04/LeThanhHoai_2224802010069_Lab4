import 'package:flutter/material.dart';

import '../controllers/crud_services.dart';

class UpdateContact extends StatefulWidget {
  final String docID;
  final String name;
  final String phone;
  final String email;

  const UpdateContact({
    super.key,
    required this.docID,
    required this.name,
    required this.phone,
    required this.email,
  });

  @override
  State<UpdateContact> createState() => _UpdateContactState();
}

class _UpdateContactState extends State<UpdateContact> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  @override
  void initState() {
    _nameController = TextEditingController(text: widget.name);
    _phoneController = TextEditingController(text: widget.phone);
    _emailController = TextEditingController(text: widget.email);
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff8f5),
      appBar: AppBar(
        backgroundColor: const Color(0xfffff8f5),
        elevation: 0,
        title: const Text("Update Contact"),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              SizedBox(
                width: MediaQuery.of(context).size.width * .9,
                child: TextFormField(
                  controller: _nameController,
                  validator: (value) =>
                      value!.isEmpty ? "Name cannot be empty" : null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    label: Text("Name"),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: MediaQuery.of(context).size.width * .9,
                child: TextFormField(
                  controller: _phoneController,
                  validator: (value) =>
                      value!.isEmpty ? "Phone cannot be empty" : null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    label: Text("Phone"),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: MediaQuery.of(context).size.width * .9,
                child: TextFormField(
                  controller: _emailController,
                  validator: (value) =>
                      value!.isEmpty ? "Email cannot be empty" : null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    label: Text("Email"),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 60,
                width: MediaQuery.of(context).size.width * .9,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      CRUDService()
                          .updateContact(
                        _nameController.text,
                        _phoneController.text,
                        _emailController.text,
                        widget.docID,
                      )
                          .then((value) {
                        showMessage("Contact Updated");
                        Navigator.pop(context);
                      });
                    }
                  },
                  child: const Text("Update"),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 60,
                width: MediaQuery.of(context).size.width * .9,
                child: OutlinedButton(
                  onPressed: () {
                    CRUDService().deleteContact(widget.docID).then((value) {
                      showMessage("Contact Deleted");
                      Navigator.pop(context);
                    });
                  },
                  child: const Text("Delete"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}