import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../cubits/auth_cubit.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser user;
  final bool isShelter;

  const ProfileScreen({super.key, required this.user, required this.isShelter});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _avatarController = TextEditingController();
  final _phoneController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isEditing = false;

  final ImagePicker _picker = ImagePicker();
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name ?? '';
    _avatarController.text = widget.user.avatarUrl ?? '';
    _phoneController.text = widget.user.phone ?? '';
    _latController.text = widget.user.latitude?.toString() ?? '';
    _lngController.text = widget.user.longitude?.toString() ?? '';
    _descriptionController.text = widget.user.description ?? '';
  }

  Future<void> _pickAndUploadAvatar() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    setState(() => _isUploadingAvatar = true);
    try {
      final Uint8List bytes = await picked.readAsBytes();
      final path = 'avatars/${userId}_${DateTime.now().millisecondsSinceEpoch}_${picked.name}';

      final client = Supabase.instance.client;
      await client.storage.from('pets_images').uploadBinary(path, bytes);
      final publicUrl = client.storage.from('pets_images').getPublicUrl(path);

      _avatarController.text = publicUrl;

      await context.read<AuthCubit>().updateProfile(avatarUrl: publicUrl);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto de perfil actualizada')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al subir la foto de perfil: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _avatarController.dispose();
    _phoneController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final avatarUrl = _avatarController.text.trim();
    final phone = _phoneController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    final description = _descriptionController.text.trim();

    await context.read<AuthCubit>().updateProfile(
      name: name.isEmpty ? null : name,
      avatarUrl: avatarUrl.isEmpty ? null : avatarUrl,
      latitude: lat,
      longitude: lng,
      description: description.isEmpty ? null : description,
      phone: phone.isEmpty ? null : phone,
    );

    if (!mounted) return;

    setState(() {
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado exitosamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveProfile,
            )
          else
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFFFE0B2),
                  backgroundImage: _avatarController.text.isNotEmpty
                      ? NetworkImage(_avatarController.text)
                      : null,
                  child: _avatarController.text.isEmpty
                      ? Text(
                          (widget.user.name ?? widget.user.email ?? 'U').substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              if (_isEditing)
                Center(
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingAvatar ? null : _pickAndUploadAvatar,
                    icon: const Icon(Icons.photo_camera_back_outlined),
                    label: Text(_isUploadingAvatar ? 'Subiendo foto...' : 'Cambiar foto de perfil'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (_isEditing)
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                )
              else
                Center(
                  child: Text(
                    widget.user.name ?? 'Sin nombre',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  widget.user.email ?? '',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 24),
              if (_isEditing) ...[
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono de contacto',
                    border: OutlineInputBorder(),
                    hintText: '+593 999 999 999',
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.isShelter) ...[
                  TextField(
                    controller: _latController,
                    decoration: const InputDecoration(
                      labelText: 'Latitud',
                      border: OutlineInputBorder(),
                      hintText: '-0.1807',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _lngController,
                    decoration: const InputDecoration(
                      labelText: 'Longitud',
                      border: OutlineInputBorder(),
                      hintText: '-78.4678',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Descripción del refugio',
                      border: OutlineInputBorder(),
                      hintText: 'Teléfono, dirección, horarios, etc.',
                    ),
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 24),
                ],
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isShelter ? 'Información del refugio' : 'Información del usuario',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(label: 'Rol', value: widget.isShelter ? 'Refugio' : 'Adoptante'),
                      if (widget.user.phone != null && widget.user.phone!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _InfoRow(label: 'Teléfono', value: widget.user.phone!),
                      ],
                      if (widget.user.latitude != null && widget.user.longitude != null) ...[
                        const SizedBox(height: 8),
                        _InfoRow(label: 'Ubicación', value: '${widget.user.latitude}, ${widget.user.longitude}'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Botón para cambiar contraseña
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: context.read<AuthCubit>(),
                        child: const ChangePasswordScreen(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.lock_reset),
                label: const Text('Cambiar contraseña'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4ECDC4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.isShelter)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline, color: Color(0xFF4ECDC4)),
                            const SizedBox(width: 8),
                            Text(
                              'Sobre tu refugio',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.user.description != null && widget.user.description!.isNotEmpty
                              ? widget.user.description!
                              : 'No hay descripción. Usa el botón de editar para agregar información de contacto como teléfono, dirección y horarios.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: widget.user.description == null || widget.user.description!.isEmpty
                                ? Colors.grey
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Consejo para tu perfil',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Mantén tu nombre y correo actualizados en la cuenta. Así el refugio podrá identificarte mejor cuando revisen tus solicitudes.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
