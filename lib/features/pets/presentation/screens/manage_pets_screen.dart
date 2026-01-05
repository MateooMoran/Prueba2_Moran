import 'package:flutter/material.dart';

import '../../data/repositories/pets_repository_impl.dart';
import '../../domain/entities/pet.dart';

class ManagePetsScreen extends StatefulWidget {
  final String shelterId;

  const ManagePetsScreen({super.key, required this.shelterId});

  @override
  State<ManagePetsScreen> createState() => _ManagePetsScreenState();
}

class _ManagePetsScreenState extends State<ManagePetsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _speciesCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  final _repo = PetsRepositoryImpl();
  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final pet = Pet(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        shelterId: widget.shelterId,
        name: _nameCtrl.text.trim(),
        species: _speciesCtrl.text.trim(),
        breed: _breedCtrl.text.trim().isEmpty ? null : _breedCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text.trim()),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        imageUrl: null,
      );
      await _repo.createPet(pet);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mascota creada correctamente')),
      );
      _formKey.currentState!.reset();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar mascota')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _speciesCtrl,
                decoration: const InputDecoration(labelText: 'Especie'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _breedCtrl,
                decoration: const InputDecoration(labelText: 'Raza (opcional)'),
              ),
              TextFormField(
                controller: _ageCtrl,
                decoration: const InputDecoration(labelText: 'Edad (opcional)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Guardar mascota'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
