import 'package:flutter/material.dart';
import '../core/models/tag_data.dart';
import '../services/tag_data_service.dart';

class TagDataEntryScreen extends StatefulWidget {
  final TagData tagData;

  const TagDataEntryScreen({required this.tagData, super.key});

  @override
  State<TagDataEntryScreen> createState() => _TagDataEntryScreenState();
}

class _TagDataEntryScreenState extends State<TagDataEntryScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final speciesController = TextEditingController();
  final coordinatesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submitTagData() {
    if (_formKey.currentState!.validate()) {
      final updatedTagData = widget.tagData.copyWith(
        name: nameController.text,
        age: ageController.text,
        species: speciesController.text,
        coordinates: coordinatesController.text,
        dateTagged: DateTime.now(),
      );

      TagDataService.save(updatedTagData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tag data saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      int count = 0;
      Navigator.of(context).popUntil((_) => count++ >= 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Tree Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tag EPC:', style: Theme.of(context).textTheme.titleMedium),
              Text(
                widget.tagData.epc,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: speciesController,
                decoration: const InputDecoration(
                  labelText: 'Species',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a species' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: ageController,
                decoration: const InputDecoration(
                  labelText: 'Age (Optional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: coordinatesController,
                decoration: const InputDecoration(
                  labelText: 'GPS Coordinates (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitTagData,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Text('Save Data'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
