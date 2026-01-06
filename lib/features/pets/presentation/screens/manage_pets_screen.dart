import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/pets_remote_data_source.dart';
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

  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _speciesFilter;

  final _repo = PetsRepositoryImpl();
  bool _isSaving = false;
  final _picker = ImagePicker();
  List<XFile> _imageFiles = [];
  List<Pet> _pets = [];
  bool _isLoadingPets = true;
  Pet? _editingPet;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;

    final limited = picked.take(3).toList();
    setState(() {
      _imageFiles = limited;
    });

    if (picked.length > 3 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solo se permiten hasta 3 imágenes por mascota.'),
        ),
      );
    }
  }

  Future<void> _loadPets() async {
    setState(() => _isLoadingPets = true);
    try {
      final list = await _repo.getShelterPets(widget.shelterId);
      if (!mounted) return;
      setState(() {
        _pets = list;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al cargar mascotas: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingPets = false);
      }
    }
  }

  Future<void> _deletePet(String petId) async {
    // Confirmar antes de eliminar
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar mascota?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _repo.deletePet(petId);
      await _loadPets();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Mascota eliminada'),
          backgroundColor: Color(0xFF4ECDC4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al eliminar: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final dataSource = PetsRemoteDataSource(Supabase.instance.client);

      // Subir nuevas imágenes (si las hay) y quedarse con máximo 3 URLs
      List<String> galleryUrls = [];
      for (final file in _imageFiles) {
        final url = await dataSource.uploadPetImage(file);
        if (url != null) {
          galleryUrls.add(url);
          if (galleryUrls.length >= 3) break;
        }
      }

      String? imageUrl = _editingPet?.imageUrl;
      if (galleryUrls.isNotEmpty) {
        imageUrl = galleryUrls.first;
      }

      final pet = Pet(
        id: _editingPet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        shelterId: widget.shelterId,
        name: _nameCtrl.text.trim(),
        species: _speciesCtrl.text.trim(),
        breed: _breedCtrl.text.trim().isEmpty ? null : _breedCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text.trim()),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        imageUrl: imageUrl,
      );

      String petId;
      if (_editingPet == null) {
        final created = await _repo.createPet(pet);
        petId = created.id;
      } else {
        await _repo.updatePet(pet);
        petId = pet.id;
      }

      // Guardar galería de imágenes solo si se seleccionaron nuevas
      if (galleryUrls.isNotEmpty) {
        await dataSource.savePetImages(petId, galleryUrls);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editingPet == null
                ? '✅ Mascota creada correctamente'
                : '✅ Mascota actualizada correctamente',
          ),
          backgroundColor: const Color(0xFF4ECDC4),
        ),
      );
      _formKey.currentState!.reset();
      _nameCtrl.clear();
      _speciesCtrl.clear();
      _breedCtrl.clear();
      _ageCtrl.clear();
      _descCtrl.clear();
      setState(() {
        _imageFiles = [];
        _editingPet = null;
      });
      await _loadPets();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al guardar: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _speciesCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _descCtrl.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Mascotas')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Header explicativo
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF6B9D), Color(0xFFFFB6C1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B9D).withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.pets,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Administra tus mascotas',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Aquí puedes crear y gestionar tus mascotas en adopción',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              
              Text(
                _editingPet == null ? 'Nueva mascota' : 'Editar mascota',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _speciesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Especie',
                  hintText: 'Ej: Perro, Gato, Conejo',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _breedCtrl,
                decoration: const InputDecoration(
                  labelText: 'Raza (opcional)',
                  hintText: 'Ej: Labrador, Siamés',
                  prefixIcon: Icon(Icons.info_outline),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _ageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Edad (opcional)',
                  hintText: 'En años',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Cuéntanos sobre la personalidad y características',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _pickImages,
                icon: const Icon(Icons.photo_library),
                label: const Text('Seleccionar imágenes (máx. 3)'),
              ),
              if (_imageFiles.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '✅ ${_imageFiles.length} imagen(es) seleccionada(s)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF4ECDC4),
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
              if (_imageFiles.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageFiles.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final file = _imageFiles[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: kIsWeb
                              ? FutureBuilder<Uint8List>(
                                  future: file.readAsBytes(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                      );
                                    }
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  },
                                )
                              : Image.file(
                                  File(file.path),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(_editingPet == null ? Icons.add : Icons.save),
                label: Text(_editingPet == null ? 'Guardar mascota' : 'Guardar cambios'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
              ),
              if (_editingPet != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : () {
                    setState(() {
                      _editingPet = null;
                      _nameCtrl.clear();
                      _speciesCtrl.clear();
                      _breedCtrl.clear();
                      _ageCtrl.clear();
                      _descCtrl.clear();
                      _imageFiles = [];
                    });
                  },
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancelar edición'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  const Icon(Icons.list_alt, color: Color(0xFFFF6B9D)),
                  const SizedBox(width: 8),
                  Text(
                    'Tus mascotas publicadas',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Buscar mascotas',
                        hintText: 'Nombre, especie, raza...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      value: _speciesFilter,
                      decoration: const InputDecoration(
                        labelText: 'Especie',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Todas')),
                        DropdownMenuItem(value: 'perro', child: Text('Perros')),
                        DropdownMenuItem(value: 'gato', child: Text('Gatos')),
                        DropdownMenuItem(value: 'conejo', child: Text('Conejos')),
                        DropdownMenuItem(value: 'ave', child: Text('Aves')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _speciesFilter = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isLoadingPets)
                const Center(child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ))
              else if (_pets.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.pets_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aún no has registrado mascotas',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._filteredPets().map(
                  (pet) => Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: pet.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                pet.imageUrl!,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const CircleAvatar(child: Icon(Icons.pets)),
                      title: Text(pet.name),
                      subtitle: Text(
                        pet.breed?.isNotEmpty == true
                            ? '${pet.species} · ${pet.breed}'
                            : pet.species,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () {
                              setState(() {
                                _editingPet = pet;
                                _nameCtrl.text = pet.name;
                                _speciesCtrl.text = pet.species;
                                _breedCtrl.text = pet.breed ?? '';
                                _ageCtrl.text = pet.age?.toString() ?? '';
                                _descCtrl.text = pet.description ?? '';
                              _imageFiles = []; // se mantiene la URL existente hasta que se suban otras
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deletePet(pet.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Pet> _filteredPets() {
    var list = List<Pet>.from(_pets);

    if (_searchQuery.isNotEmpty) {
      list = list.where((pet) {
        final name = pet.name.toLowerCase();
        final species = pet.species.toLowerCase();
        final breed = pet.breed?.toLowerCase() ?? '';
        return name.contains(_searchQuery) ||
            species.contains(_searchQuery) ||
            breed.contains(_searchQuery);
      }).toList();
    }

    if (_speciesFilter != null && _speciesFilter!.isNotEmpty) {
      list = list
          .where((pet) =>
              pet.species.toLowerCase() == _speciesFilter!.toLowerCase())
          .toList();
    }

    return list;
  }
}
