import 'package:agenda/features/group/presentation/provider/group_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../users/presentation/providers/auth_provider.dart';
import '../providers/agenda_provider.dart';
import '../../domain/entities/agenda_entity.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:typed_data';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _filtroSeleccionado = 'General';
  final List<String> _filtros = ['General', 'Tareas', 'Apuntes', 'Investigación'];

  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  String _tipoSeleccionado = 'tarea';

  @override
  void initState() {
    super.initState();
    // Buenas prácticas: Llamar a la API justo después de que se construye la vista
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgendaProvider>().fetchAgendas();
      context.read<GroupProvider>().fetchGroups();
    });
  }

  @override
  void dispose() {
    // El método dispose vive totalmente AFUERA y separado del initState
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose(); // <-- El super.dispose() va obligatoriamente al final aquí
  } // <-- ESTE CORCHETE CIERRA EL `dispose`

  @override
  Widget build(BuildContext context) {
    // context.watch() escucha activamente los cambios de estado
    final agendaProvider = context.watch<AgendaProvider>();
    final agendas = agendaProvider.agendas;
    final isLoading = agendaProvider.isLoading;

    final groupProvider = context.watch<GroupProvider>();
    final grupos = groupProvider.groups;
    final isGroupLoading = groupProvider.isLoading;

    // 🔥 NUEVO: Escuchamos la autenticación para obtener el nombre
    final authProvider = context.watch<AuthProvider>();
    // Ajusta "user?.nombre" según cómo se llame la propiedad en tu modelo de usuario
    final nombreUsuario = authProvider.user?.nombre ?? 'Luis';

    // 🔥 NUEVO: Lógica de filtrado en tiempo real
    List<AgendaEntity> agendasFiltradas = agendas;

    if (_filtroSeleccionado != 'General') {
      // Convertimos el filtro visual al formato de tu base de datos
      String tipoBD = _filtroSeleccionado.toLowerCase();
      if (tipoBD == 'tareas') tipoBD = 'tarea';
      if (tipoBD == 'apuntes') tipoBD = 'apunte';

      agendasFiltradas = agendas.where((agenda) => agenda.tipo.toLowerCase() == tipoBD).toList();
    }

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
              title: Text(
                'Hola, $nombreUsuario 👋',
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
          if (isGroupLoading)
            const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
          else if (grupos.isEmpty)
            const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(20), child: Text('No hay grupos.')))
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.3,
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final grupo = grupos[index];
                    final colores = [Colors.orangeAccent, Colors.lightBlueAccent, Colors.pinkAccent, Colors.purpleAccent];

                    return _buildGroupCard(grupo.nombre, colores[index % colores.length]);
                  },
                  childCount: grupos.length,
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

                    final agenda = agendasFiltradas[index];
                    // CORRECCIÓN: Ahora pasamos context, agenda.id y los demás datos
                    return _buildAgendaCard(
                        context,
                        agenda.id,
                        agenda.titulo,
                        agenda.tipo,
                        agenda.descripcion,
                        agenda.media
                    );
                  },
                  childCount: agendasFiltradas.length,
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

  Widget _buildAgendaCard(BuildContext context, int id, String titulo, String tipo, String descripcion, String? media) {
    // Escuchamos si ESTE item en particular o la app general está subiendo algo
    final isUploading = context.watch<AgendaProvider>().isUploading;

    print('Agenda ID: $id | Título: $titulo | Media: $media');

    final tieneArchivo = media != null && media.isNotEmpty;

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

            // Botón para adjuntar archiv
            Wrap(
              spacing: 8.0, // Espacio horizontal entre botones
              runSpacing: 8.0, // Espacio vertical si se amontonan
              children: [
                // Tu botón original de adjuntar (ahora más pequeño)
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file, size: 16),
                  label: Text(tieneArchivo ? 'Reemplazar' : 'Adjuntar', style: const TextStyle(fontSize: 12)),
                  onPressed: isUploading ? null : () async {
                    // 1. Abrimos el selector obligando a que traiga los bytes (withData: true)
                    FilePickerResult? result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['jpg', 'png', 'pdf', 'webp', 'gif'],
                      withData: true, // 🔥 ESTO ES VITAL PARA WEB
                    );

                    // 🚨 CERO PATHS AQUÍ: Solo preguntamos por los bytes
                    if (result != null && result.files.single.bytes != null) {
                      final fileBytes = result.files.single.bytes!;
                      final fileName = result.files.single.name;

                      // 2. Usamos context.read para ejecutar la subida
                      if (context.mounted) {
                        final exito = await context.read<AgendaProvider>().uploadFileToAgenda(id, fileBytes, fileName);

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

                // 🔥 EL NUEVO BOTÓN PARA VER EL ARCHIVO
                if (tieneArchivo)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.tertiary,
                    ),
                    icon: const Icon(Icons.remove_red_eye, size: 16),
                    label: const Text('Ver Archivo', style: TextStyle(fontSize: 12)),
                    onPressed: () async {
                      // Construimos la URL completa
                      final urlString = 'http://107.23.198.50/$media';
                      final uri = Uri.parse(urlString);

                      // 🔥 Usamos url_launcher para abrirla
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No se pudo abrir el archivo'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
        // Botón de eliminar con Diálogo
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // Evita que el Row ocupe todo el ancho
          children: [
            // ✏️ NUEVO BOTÓN DE EDITAR
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue),
              onPressed: () {
                _mostrarModalEditarAgenda(context, id, titulo, descripcion, tipo);
              },
            ),
            // 🗑️ TU BOTÓN DE ELIMINAR ACTUAL
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Eliminar Agenda'),
                    content: const Text('¿Estás seguro de que deseas eliminar este elemento?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                        onPressed: () async {
                          Navigator.pop(dialogContext);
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
          ],
        ),
      ),
    );
  }

  void _mostrarModalCrearAgenda(BuildContext context) {
    // Limpiamos los campos cada vez que se abre el modal
    _tituloController.clear();
    _descripcionController.clear();
    _tipoSeleccionado = 'tarea';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, // Evita que el teclado tape el botón
          top: 20, left: 20, right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Crear Nueva Agenda', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Campo de Título conectado
            TextField(
              controller: _tituloController,
              decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),

            // Campo de Descripción conectado
            TextField(
              controller: _descripcionController,
              decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),

            // Selector (Dropdown) para cumplir con el parámetro "tipo" de tu FastAPI
            DropdownButtonFormField<String>(
              value: _tipoSeleccionado,
              decoration: const InputDecoration(labelText: 'Tipo de Agenda', border: OutlineInputBorder()),
              items: ['tarea', 'apunte', 'investigación']
                  .map((tipo) => DropdownMenuItem(value: tipo, child: Text(tipo)))
                  .toList(),
              onChanged: (value) {
                if (value != null) _tipoSeleccionado = value;
              },
            ),
            const SizedBox(height: 20),

            // Botón de guardar con la lógica real
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () async {
                  final titulo = _tituloController.text.trim();
                  final desc = _descripcionController.text.trim();

                  // Validación básica antes de gastar datos de red
                  if (titulo.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('El título es obligatorio ⚠️'), backgroundColor: Colors.orange),
                    );
                    return;
                  }

                  // 🚀 LLAMADA REAL AL PROVIDER: Envía los datos a la API
                  await context.read<AgendaProvider>().addAgenda(titulo, desc, _tipoSeleccionado);

                  if (context.mounted) {
                    Navigator.pop(context); // Cierra el modal de abajo
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Agenda creada con éxito 🚀'), backgroundColor: Colors.green),
                    );
                  }
                },
                child: const Text('Guardar'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _mostrarModalEditarAgenda(BuildContext context, int id, String tituloActual, String descActual, String tipoActual) {
    // 1. Rellenamos los campos con los datos actuales
    _tituloController.text = tituloActual;
    _descripcionController.text = descActual;
    _tipoSeleccionado = tipoActual.toLowerCase(); // Aseguramos minúsculas para el dropdown

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20, left: 20, right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Editar Agenda', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            TextField(
              controller: _tituloController,
              decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _descripcionController,
              decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _tipoSeleccionado,
              decoration: const InputDecoration(labelText: 'Tipo de Agenda', border: OutlineInputBorder()),
              items: ['tarea', 'apunte', 'investigación', 'personalizado']
                  .map((tipo) => DropdownMenuItem(value: tipo, child: Text(tipo)))
                  .toList(),
              onChanged: (value) {
                if (value != null) _tipoSeleccionado = value;
              },
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () async {
                  final titulo = _tituloController.text.trim();
                  final desc = _descripcionController.text.trim();

                  if (titulo.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('El título es obligatorio ⚠️'), backgroundColor: Colors.orange),
                    );
                    return;
                  }

                  // 🚀 LLAMADA REAL AL PROVIDER: Actualiza la agenda usando el ID
                  final exito = await context.read<AgendaProvider>().updateAgenda(id, titulo, desc, _tipoSeleccionado);

                  if (context.mounted) {
                    Navigator.pop(context); // Cierra el modal
                    if (exito) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Agenda actualizada 🚀'), backgroundColor: Colors.green),
                      );
                    }
                  }
                },
                child: const Text('Actualizar Guardar'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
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