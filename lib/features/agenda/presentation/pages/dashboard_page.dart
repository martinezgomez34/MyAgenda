import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../users/presentation/providers/auth_provider.dart';
import '../providers/agenda_provider.dart';


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _filtroSeleccionado = 'General';
  final List<String> _filtros = ['General', 'Tareas', 'Apuntes', 'Investigación'];

  @override
  void initState() {
    super.initState();
    // Buenas prácticas: Llamar a la API justo después de que se construye la vista
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgendaProvider>().fetchAgendas();
    });
  }

  @override
  Widget build(BuildContext context) {
    // context.watch() escucha activamente los cambios de estado
    final agendaProvider = context.watch<AgendaProvider>();
    final agendas = agendaProvider.agendas;
    final isLoading = agendaProvider.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7), // Color de fondo limpio (estilo iOS/Material 3)
      body: CustomScrollView(
        slivers: [
          // 1. Appbar con nombre de usuario y botón de salir (Requisito)
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                'Hola, Usuario 👋',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.tertiary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Cerrar sesión',
                onPressed: () {
                  // Limpiar el estado y regresar al Login
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                },
              ),
            ],
          ),

          // 2. Filtros horizontales
          SliverToBoxAdapter(
            child: _buildFiltros(),
          ),

          // 3. Título de Sección de Grupos
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Text(
                'Mis Grupos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // 4. Grid de Tarjetas de Grupos (Requisito visual)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Dos columnas
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.3, // Proporción de la tarjeta
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  // Datos dummy para grupos, ya que luego haremos su feature
                  final colores = [Colors.orangeAccent, Colors.lightBlueAccent, Colors.pinkAccent];
                  return _buildGroupCard('Grupo ${index + 1}', colores[index % 3]);
                },
                childCount: 2, // Mostrar 2 grupos por ahora
              ),
            ),
          ),

          // 5. Título de Sección de Agendas
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(left: 20.0, right: 20.0, top: 25.0, bottom: 10.0),
              child: Text(
                'Todas las Agendas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // 6. Lista de Agendas con manejo de estado
          if (isLoading)
            const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (agendas.isEmpty)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Text('No hay agendas creadas aún.'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final agenda = agendas[index];

                    // CORRECCIÓN: Ahora pasamos context, agenda.id y los demás datos
                    return _buildAgendaCard(
                        context,
                        agenda.id,
                        agenda.titulo,
                        agenda.tipo,
                        agenda.descripcion
                    );
                  },
                  childCount: agendas.length,
                ),
              ),
            ),

          // Padding inferior para que no quede pegado al final
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),

      // Botón flotante para crear nueva agenda (CRUD)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Aquí abriremos el Modal o Pantalla para crear agenda
          _mostrarModalCrearAgenda(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Agenda'),
      ),
    );
  }

  // --- WIDGETS MODULARES PARA MANTENER EL CÓDIGO LIMPIO ---

  Widget _buildFiltros() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        itemCount: _filtros.length,
        itemBuilder: (context, index) {
          final filtro = _filtros[index];
          final isSelected = _filtroSeleccionado == filtro;

          return Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: ChoiceChip(
              label: Text(filtro),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filtroSeleccionado = filtro;
                });
                // Podrías filtrar localmente las agendas aquí
              },
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isSelected ? Theme.of(context).colorScheme.onPrimaryContainer : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupCard(String titulo, Color colorBase) {
    return Card(
      elevation: 4,
      shadowColor: colorBase.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [colorBase, colorBase.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Icon(Icons.folder_shared, color: Colors.white, size: 30),
            const Spacer(),
            Text(
              titulo,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgendaCard(BuildContext context, int id, String titulo, String tipo, String descripcion) {
    // Escuchamos si ESTE item en particular o la app general está subiendo algo
    final isUploading = context.watch<AgendaProvider>().isUploading;

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(Icons.event_note, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(descripcion, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),

            // Botón para adjuntar archivo
            OutlinedButton.icon(
              icon: const Icon(Icons.attach_file, size: 16),
              label: const Text('Adjuntar PDF/Imagen', style: TextStyle(fontSize: 12)),
              onPressed: isUploading ? null : () async {
                // 1. Abrimos el selector de archivos nativo
                FilePickerResult? result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['jpg', 'png', 'pdf', 'webp', 'gif'], // Tipos permitidos por tu API
                );

                if (result != null && result.files.single.path != null) {
                  final path = result.files.single.path!;

                  // 2. Usamos context.read para ejecutar la subida (Provider)
                  if (context.mounted) {
                    final exito = await context.read<AgendaProvider>().uploadFileToAgenda(id, path);

                    if (exito && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Archivo subido con éxito 🚀'), backgroundColor: Colors.green),
                      );
                    } else if (context.mounted) {
                      final error = context.read<AgendaProvider>().errorMessage;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error ?? 'Error al subir'), backgroundColor: Colors.red),
                      );
                    }
                  }
                }
              },
            ),
          ],
        ),
        // Botón de eliminar con Diálogo
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () {
            // Mostrar diálogo de confirmación
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Eliminar Agenda'),
                content: const Text('¿Estás seguro de que deseas eliminar este elemento?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext), // Cierra el diálogo
                    child: const Text('Cancelar'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () async {
                      Navigator.pop(dialogContext); // Cierra el diálogo primero

                      // Llama al DELETE usando context.read
                      final exito = await context.read<AgendaProvider>().deleteAgenda(id);

                      if (exito && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Eliminado correctamente')),
                        );
                      }
                    },
                    child: const Text('Eliminar'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _mostrarModalCrearAgenda(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _CrearAgendaModal(),
    );
  }
}

class _CrearAgendaModal extends StatefulWidget {
  const _CrearAgendaModal();

  @override
  State<_CrearAgendaModal> createState() => _CrearAgendaModalState();
}

class _CrearAgendaModalState extends State<_CrearAgendaModal> {
  final _tituloController = TextEditingController();
  final _descController = TextEditingController();
  String _tipoSeleccionado = 'tarea';
  bool _isSaving = false;

  final List<String> _tipos = ['tarea', 'apunte', 'investigación', 'personalizado'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24, left: 24, right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Crear Nueva Agenda', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          TextField(
            controller: _tituloController,
            decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
            maxLines: 3,
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _tipoSeleccionado,
            decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
            items: _tipos.map((tipo) => DropdownMenuItem(
              value: tipo,
              child: Text(tipo.toUpperCase()),
            )).toList(),
            onChanged: (val) => setState(() => _tipoSeleccionado = val!),
          ),
          const SizedBox(height: 24),

          FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: _isSaving ? null : () async {
              if (_tituloController.text.isEmpty) return; // Validación básica mínima

              setState(() => _isSaving = true);

              // Usamos context.read para ejecutar la acción, tal como dice tu PDF
              final exito = await context.read<AgendaProvider>().addAgenda(
                _tituloController.text,
                _descController.text,
                _tipoSeleccionado,
              );

              if (exito && context.mounted) {
                Navigator.pop(context); // Cierra el modal si fue exitoso
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Agenda creada con éxito'), backgroundColor: Colors.green),
                );
              } else {
                setState(() => _isSaving = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Error al crear la agenda'), backgroundColor: Colors.red),
                );
              }
            },
            child: _isSaving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Guardar', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}