import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/utils/constants.dart';
import 'dart:io';

class HostAddHomestayScreen extends StatefulWidget {
  const HostAddHomestayScreen({super.key});
  @override
  State<HostAddHomestayScreen> createState() => _HostAddHomestayScreenState();
}

class _HostAddHomestayScreenState extends State<HostAddHomestayScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  File? _image;
  bool _loading = false;
  String? _error, _success;
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    _checkVerified();
  }

  Future<void> _checkVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final snap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    setState(() { _verified = (snap.data()?['verified'] ?? false) == true; });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<String?> _uploadImage(File image, String homestayId) async {
    final ref = FirebaseStorage.instance.ref().child('homestay_images/$homestayId.jpg');
    await ref.putFile(image);
    return await ref.getDownloadURL();
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; _success = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not logged in.');
      if (_image == null) throw Exception('Please choose a photo.');
      final doc = FirebaseFirestore.instance.collection('homestays').doc();
      final String? imgUrl = await _uploadImage(_image!, doc.id);
      await doc.set({
        'id': doc.id,
        'hostId': user.uid,
        'name': _nameController.text.trim(),
        'location': _locationController.text.trim(),
        'description': _descController.text.trim(),
        'price': int.tryParse(_priceController.text.trim()) ?? 0,
        'imageUrl': imgUrl,
        'approved': false, // Admin must approve
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() {
        _success = 'Homestay saved (pending approval)';
        _nameController.clear();
        _descController.clear();
        _priceController.clear();
        _locationController.clear();
        _image = null;
      });
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Homestay')),
      body: _verified
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Location'),
                      validator: (v) => v == null || v.isEmpty ? 'Enter location' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: 'Description'),
                      minLines: 2,
                      maxLines: 4,
                      validator: (v) => v == null || v.isEmpty ? 'Enter description' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price (Nu.)'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || int.tryParse(v) == null ? 'Enter a price' : null,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Choose Photo'),
                    ),
                    if (_image != null)
                      Padding(
                        padding: const EdgeInsets.only(top:8.0),
                        child: Image.file(_image!, height: 140),
                      ),
                    if (_loading) const SizedBox(height: 12),
                    if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
                    if (_success != null) Text(_success!, style: const TextStyle(color: Colors.green)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loading
                          ? null
                          : () { if (_formKey.currentState!.validate()) _submit(); },
                      child: _loading ? const CircularProgressIndicator() : const Text('Save Listing'),
                    ),
                  ],
                ),
              ),
            )
          : const Center(
              child: Text('Your host account is pending admin approval.'),
            ),
    );
  }
}
