import 'package:flutter/material.dart';
    import 'package:shared_preferences/shared_preferences.dart';
    import 'dart:convert';

    void main() {
      runApp(const ObraManagerApp());
    }

    class ObraManagerApp extends StatelessWidget {
      const ObraManagerApp({super.key});

      @override
      Widget build(BuildContext context) {
        return MaterialApp(
          title: 'Obra Manager',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B87)),
            scaffoldBackgroundColor: const Color(0xFFF5F7F8),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF5F7F8),
              foregroundColor: Color(0xFF17313B),
              elevation: 0,
            ),
          ),
          home: const ProjectsPage(),
        );
      }
    }

    const Map<String, List<String>> categories = {
      'Reforma': [
        'Baños', 'Cocinas', 'Dormitorios', 'Salones', 'Pasillos y recibidores',
        'Terrazas y balcones', 'Fachadas', 'Cubiertas y tejados', 'Garajes',
        'Locales comerciales', 'Oficinas', 'Escaleras', 'Zonas comunes',
        'Instalaciones generales', 'Reforma integral', 'Otros'
      ],
      'Construcción': [
        'Vivienda unifamiliar', 'Edificio residencial', 'Local comercial',
        'Oficina', 'Nave industrial', 'Ampliación de vivienda', 'Garaje',
        'Piscina', 'Cerramientos y vallados', 'Urbanización', 'Cimentación',
        'Estructura', 'Otros'
      ],
      'Mantenimiento': [
        'Fontanería', 'Electricidad', 'Climatización', 'Calefacción',
        'Albañilería', 'Pintura', 'Carpintería', 'Cerrajería',
        'Cubiertas e impermeabilización', 'Fachadas', 'Saneamiento y desagües',
        'Ascensores', 'Jardinería', 'Limpieza', 'PCI',
        'Mantenimiento preventivo', 'Mantenimiento correctivo', 'Otros'
      ],
    };

    const List<String> units = [
      'ud', 'm', 'm²', 'm³', 'kg', 't', 'h', 'día', 'l'
    ];

    const Map<String, List<String>> taskCatalog = {
      'Baños': [
        'Demolición de alicatado', 'Demolición de pavimento',
        'Retirada de sanitarios', 'Ejecución de tabique',
        'Instalación de fontanería', 'Instalación eléctrica',
        'Impermeabilización', 'Colocación de alicatado',
        'Colocación de pavimento', 'Falso techo', 'Instalación de inodoro',
        'Instalación de lavabo', 'Instalación de plato de ducha',
        'Instalación de mampara', 'Pintura'
      ],
      'Cocinas': [
        'Demolición de revestimientos', 'Retirada de mobiliario',
        'Instalación de fontanería', 'Instalación eléctrica',
        'Colocación de pavimento', 'Colocación de alicatado',
        'Montaje de muebles', 'Instalación de encimera',
        'Instalación de fregadero', 'Instalación de grifería', 'Pintura'
      ],
      'Dormitorios': [
        'Demolición de tabiques', 'Ejecución de tabiques',
        'Trasdosado de Pladur', 'Falso techo de Pladur',
        'Instalación eléctrica', 'Colocación de pavimento',
        'Instalación de puertas', 'Pintura'
      ],
      'Oficinas': [
        'Demolición', 'Ejecución de tabiques de Pladur',
        'Trasdosado de Pladur', 'Aislamiento acústico',
        'Falso techo de Pladur', 'Instalación eléctrica',
        'Instalación de iluminación', 'Instalación de datos',
        'Instalación de climatización', 'Instalación de fontanería',
        'Colocación de pavimento', 'Instalación de puertas',
        'Pintura', 'Limpieza final'
      ],
    };

    class ProjectsPage extends StatefulWidget {
      const ProjectsPage({super.key});

      @override
      State<ProjectsPage> createState() => _ProjectsPageState();
    }

    class _ProjectsPageState extends State<ProjectsPage> {
      List<Map<String, dynamic>> projects = [];
      bool loading = true;

      @override
      void initState() {
        super.initState();
        loadProjects();
      }

      Future<void> loadProjects() async {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString('obra_manager_projects');
        if (raw != null) {
          final decoded = jsonDecode(raw) as List;
          projects = decoded
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
        }
        if (mounted) setState(() => loading = false);
      }

      Future<void> saveProjects() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('obra_manager_projects', jsonEncode(projects));
      }

      Future<void> addProject() async {
        final controller = TextEditingController();
        String selectedType = 'Reforma';

        final result = await showDialog<Map<String, String>>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Nuevo proyecto'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Qué tipo de proyecto quieres crear?',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          avatar: const Icon(Icons.home_repair_service, size: 18),
                          label: const Text('Reforma'),
                          selected: selectedType == 'Reforma',
                          onSelected: (_) {
                            setDialogState(() => selectedType = 'Reforma');
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.apartment, size: 18),
                          label: const Text('Construcción'),
                          selected: selectedType == 'Construcción',
                          onSelected: (_) {
                            setDialogState(() => selectedType = 'Construcción');
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.build, size: 18),
                          label: const Text('Mantenimiento'),
                          selected: selectedType == 'Mantenimiento',
                          onSelected: (_) {
                            setDialogState(() => selectedType = 'Mantenimiento');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del proyecto',
                        hintText: 'Ej. Reforma Toledo 50',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) return;
                    Navigator.pop(context, {
                      'name': name,
                      'type': selectedType,
                    });
                  },
                  child: const Text('Crear'),
                ),
              ],
            ),
          ),
        );

        controller.dispose();
        if (result == null) return;

        setState(() {
          projects.add({
            'name': result['name']!,
            'type': result['type']!,
            'spaces': <Map<String, dynamic>>[],
          });
        });
        await saveProjects();
      }

      Future<void> deleteProject(int index) async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar proyecto'),
            content: Text('¿Quieres eliminar "${projects[index]['name']}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        );
        if (confirm != true) return;
        setState(() => projects.removeAt(index));
        await saveProjects();
      }

      Future<void> duplicateProject(int index) async {
        final original = projects[index];
        final copy = jsonDecode(jsonEncode(original)) as Map<String, dynamic>;
        copy['name'] = '${original['name']} (copia)';
        setState(() => projects.add(copy));
        await saveProjects();
      }

      Future<void> chooseProjectType(int index) async {
        final selected = await showModalBottomSheet<String>(
          context: context,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
children: categories.keys.map((type) => ListTile(
                title: Text(type),
                onTap: () => Navigator.pop(context, type),
              )).toList(),
            ),
          ),
        );
        if (selected == null) return;
        setState(() => projects[index]['type'] = selected);
        await saveProjects();
      }

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Obra Manager',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: addProject,
            icon: const Icon(Icons.add),
            label: const Text('Nuevo proyecto'),
          ),
          body: loading
              ? const Center(child: CircularProgressIndicator())
              : projects.isEmpty
                  ? const Center(
                      child: Text('Todavía no tienes proyectos.\\nPulsa “Nuevo proyecto” para comenzar.',
                          textAlign: TextAlign.center),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: projects.length,
                      itemBuilder: (context, index) {
                        final project = projects[index];
                        final spaces = (project['spaces'] as List?) ?? [];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: const Icon(Icons.construction),
                            ),
                            title: Text(project['name'] ?? 'Proyecto',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${project['type']} · ${spaces.length} espacios'),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SpacesPage(
                                    project: project,
                                    onSave: saveProjects,
                                  ),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'type') chooseProjectType(index);
                                if (value == 'duplicate') duplicateProject(index);
                                if (value == 'delete') deleteProject(index);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'type', child: Text('Cambiar tipo')),
                                PopupMenuItem(value: 'duplicate', child: Text('Duplicar')),
                                PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        );
      }
    }

    class SpacesPage extends StatefulWidget {
      final Map<String, dynamic> project;
      final Future<void> Function() onSave;

      const SpacesPage({super.key, required this.project, required this.onSave});

      @override
      State<SpacesPage> createState() => _SpacesPageState();
    }

    class _SpacesPageState extends State<SpacesPage> {
      List<Map<String, dynamic>> get spaces =>
          (widget.project['spaces'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();

      Future<void> updateSpaces(List<Map<String, dynamic>> updated) async {
        widget.project['spaces'] = updated;
        await widget.onSave();
        if (mounted) setState(() {});
      }

      Future<void> addSpace() async {
        final projectType = widget.project['type']?.toString() ?? 'Reforma';

        const spaceOptions = <String, List<String>>{
          'Reforma': [
            'Baño',
            'Cocina',
            'Dormitorio',
            'Salón',
            'Recibidor',
            'Pasillo',
            'Oficina',
            'Local comercial',
            'Fachada',
            'Terraza o balcón',
            'Patio',
            'Cubierta o tejado',
            'Garaje',
            'Zona común',
            'Instalaciones generales',
            'Reforma integral',
            'Otro',
          ],
          'Construcción': [
            'Vivienda unifamiliar',
            'Edificio residencial',
            'Edificio comercial',
            'Oficina',
            'Nave industrial',
            'Nave logística',
            'Taller',
            'Almacén',
            'Local comercial',
            'Garaje',
            'Piscina',
            'Ampliación de vivienda',
            'Urbanización',
            'Cimentación',
            'Estructura',
            'Cerramiento o vallado',
            'Otro',
          ],
          'Mantenimiento': [
            'Nave industrial',
            'Vivienda',
            'Edificio residencial',
            'Local comercial',
            'Oficina',
            'Centro comercial',
            'Edificio público',
            'Zonas comunes',
            'Maquinaria e instalaciones',
            'Instalaciones generales',
            'Otro',
          ],
        };

        final options = spaceOptions[projectType] ?? spaceOptions['Reforma']!;
        final selected = <String>{};
        final quantityControllers = {
          for (final option in options)
            option: TextEditingController(text: '1'),
        };
        final otherNameController = TextEditingController();

        final result = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Añadir espacios'),
              content: SizedBox(
                width: double.maxFinite,
                height: 430,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Qué vas a hacer en ${projectType.toLowerCase()}?',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    const Text('Selecciona los tipos y la cantidad de cada uno.'),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        children: options.map((option) {
                          final isSelected = selected.contains(option);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (value) {
                                    setDialogState(() {
                                      if (value == true) {
                                        selected.add(option);
                                      } else {
                                        selected.remove(option);
                                      }
                                    });
                                  },
                                ),
                                Expanded(child: Text(option)),
                                if (isSelected)
                                  SizedBox(
                                    width: 62,
                                    child: TextField(
                                      controller: quantityControllers[option],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      decoration: const InputDecoration(
                                        labelText: 'Cantidad',
                                        isDense: true,
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (selected.contains('Otro')) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: otherNameController,
                        decoration: const InputDecoration(
                          labelText: '¿Qué otro espacio?',
                          hintText: 'Escribe el nombre',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: selected.isEmpty
                      ? null
                      : () {
                          final quantities = <String, int>{};
                          for (final option in selected) {
                            final parsed = int.tryParse(
                              quantityControllers[option]!.text.trim(),
                            );
                            if (parsed == null || parsed < 1 || parsed > 99) {
                              return;
                            }
                              quantities[option] = parsed;
                          }

                          final otherName = otherNameController.text.trim();
                          if (selected.contains('Otro') && otherName.isEmpty) {
                            return;
                          }

                          Navigator.pop(context, {
                            'quantities': quantities,
                            'otherName': otherName,
                          });
                        },
                  child: const Text('Crear espacios'),
                ),
              ],
            ),
          ),
        );

        for (final controller in quantityControllers.values) {
          controller.dispose();
        }
        otherNameController.dispose();

        if (result == null) return;

        final quantities = Map<String, int>.from(result['quantities'] as Map);
        final otherName = result['otherName'] as String;
        final updated = spaces;

        for (final entry in quantities.entries) {
          final baseName = entry.key == 'Otro' ? otherName : entry.key;
          for (var i = 1; i <= entry.value; i++) {
            updated.add({
              'name': '${baseName} $i',
              'tasks': <Map<String, dynamic>>[],
            });
          }
        }

        await updateSpaces(updated);
      }

      Future<void> renameSpace(int index) async {
        final controller = TextEditingController(text: spaces[index]['name']);
        final name = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Editar nombre'),
            content: TextField(controller: controller, autofocus: true),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
                  child: const Text('Guardar')),
            ],
          ),
        );
        controller.dispose();
        if (name == null || name.isEmpty) return;
        final updated = spaces;
        updated[index]['name'] = name;
        await updateSpaces(updated);
      }

      Future<void> removeSpace(int index) async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar espacio'),
            content: Text('¿Eliminar "${spaces[index]['name']}" y sus partidas?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(context, true),
                  child: const Text('Eliminar')),
            ],
          ),
        );
        if (confirm != true) return;
        final updated = spaces..removeAt(index);
        await updateSpaces(updated);
      }

      @override
      Widget build(BuildContext context) {
        final currentSpaces = spaces;
        return Scaffold(
          appBar: AppBar(title: Text(widget.project['name'] ?? 'Espacios')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: addSpace,
            icon: const Icon(Icons.add),
            label: const Text('Nuevo espacio'),
          ),
          body: currentSpaces.isEmpty
              ? const Center(child: Text('No hay espacios todavía.\\nAñade el primero para comenzar.',
                  textAlign: TextAlign.center))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: currentSpaces.length,
                  itemBuilder: (context, index) {
                    final space = currentSpaces[index];
                    final taskCount = (space['tasks'] as List? ?? []).length;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: const CircleAvatar(child: Icon(Icons.meeting_room)),
                        title: Text(space['name'] ?? 'Espacio',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('$taskCount partidas'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') renameSpace(index);
                            if (value == 'delete') removeSpace(index);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Editar nombre')),
                            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TasksPage(
                                space: space,
                                projectType: widget.project['type'] ?? 'Reforma',
                                onSave: () async {
                                  final updated = spaces;
                                  updated[index] = space;
                                  await updateSpaces(updated);
                                },
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                    );
                  },
                ),
        );
      }
    }

    class TasksPage extends StatefulWidget {
      final Map<String, dynamic> space;
      final String projectType;
      final Future<void> Function() onSave;

      const TasksPage({
        super.key,
        required this.space,
        required this.projectType,
        required this.onSave,
      });

      @override
      State<TasksPage> createState() => _TasksPageState();
    }

    class _TasksPageState extends State<TasksPage> {
      List<Map<String, dynamic>> get tasks =>
          (widget.space['tasks'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();

      Future<void> updateTasks(List<Map<String, dynamic>> updated) async {
        widget.space['tasks'] = updated;
        await widget.onSave();
        if (mounted) setState(() {});
      }

      Future<void> addCustomTask() async {
        final controller = TextEditingController();
        final name = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Nueva partida'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nombre de la partida'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
                  child: const Text('Añadir')),
            ],
          ),
        );
        controller.dispose();
        if (name == null || name.isEmpty) return;
        final updated = tasks;
        updated.add({
          'name': name, 'description': '', 'unit': 'ud', 'quantity': '1',
          'length': '', 'width': '', 'height': '', 'observations': ''
        });
        await updateTasks(updated);
      }

      Future<void> addFromCatalog() async {
        final spaceName = widget.space['name']?.toString() ?? '';
        final options = taskCatalog[spaceName] ??
            [
              'Demolición', 'Preparación de superficie', 'Suministro e instalación',
              'Mano de obra', 'Reparación', 'Pintura', 'Limpieza final'
            ];
        final selected = <String>{};
        final result = await showDialog<List<String>>(
          context: context,
            builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Catálogo de partidas'),
              content: SizedBox(
                width: double.maxFinite,
                height: 360,
                child: ListView(
                  children: options.map((option) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    value: selected.contains(option),
                    onChanged: (value) {
                      setDialogState(() {
                        if (value == true) {
                          selected.add(option);
                        } else {
                          selected.remove(option);
                        }
                      });
                    },
                  )).toList(),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar')),
                FilledButton(onPressed: () => Navigator.pop(context, selected.toList()),
                    child: const Text('Añadir seleccionadas')),
              ],
            ),
          ),
        );
        if (result == null || result.isEmpty) return;
        final updated = tasks;
        for (final name in result) {
          if (updated.any((task) => task['name'] == name)) continue;
          updated.add({
            'name': name, 'description': '', 'unit': 'ud', 'quantity': '1',
            'length': '', 'width': '', 'height': '', 'observations': ''
          });
        }
        await updateTasks(updated);
      }

      Future<void> editTask(int index) async {
        final task = Map<String, dynamic>.from(tasks[index]);
        final controllers = <String, TextEditingController>{
          'name': TextEditingController(text: task['name']?.toString() ?? ''),
          'description': TextEditingController(text: task['description']?.toString() ?? ''),
          'quantity': TextEditingController(text: task['quantity']?.toString() ?? '1'),
          'length': TextEditingController(text: task['length']?.toString() ?? ''),
          'width': TextEditingController(text: task['width']?.toString() ?? ''),
          'height': TextEditingController(text: task['height']?.toString() ?? ''),
          'observations': TextEditingController(text: task['observations']?.toString() ?? ''),
        };
        String unit = task['unit']?.toString() ?? 'ud';

        final saved = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Datos de la partida'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _field(controllers['name']!, 'Nombre de la partida'),
                      _field(controllers['description']!, 'Descripción'),
                      DropdownButtonFormField<String>(
                        value: units.contains(unit) ? unit : 'ud',
                        decoration: const InputDecoration(labelText: 'Unidad'),
                        items: units.map((item) =>
                            DropdownMenuItem(value: item, child: Text(item))).toList(),
                        onChanged: (value) {
                          if (value != null) setDialogState(() => unit = value);
                        },
                      ),
                      _field(controllers['quantity']!, 'Cantidad', number: true),
                      const SizedBox(height: 8),
                      const Align(alignment: Alignment.centerLeft,
                          child: Text('Dimensiones (opcionales)',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      _field(controllers['length']!, 'Longitud', number: true),
                      _field(controllers['width']!, 'Anchura', number: true),
                      _field(controllers['height']!, 'Altura', number: true),
                      _field(controllers['observations']!, 'Observaciones', maxLines: 3),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar')),
                FilledButton(onPressed: () => Navigator.pop(context, true),
                    child: const Text('Guardar')),
              ],
            ),
          ),
        );

        if (saved == true) {
          for (final key in controllers.keys) {
            task[key] = controllers[key]!.text.trim();
          }
          task['unit'] = unit;
          if ((task['quantity'] as String).isEmpty) task['quantity'] = '1';
          final updated = tasks;
          updated[index] = task;
          await updateTasks(updated);
        }
        for (final controller in controllers.values) {
          controller.dispose();
        }
      }

      Widget _field(TextEditingController controller, String label,
          {bool number = false, int maxLines = 1}) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: controller,
            keyboardType: number
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        );
      }

      Future<void> deleteTask(int index) async {
        final updated = tasks..removeAt(index);
        await updateTasks(updated);
      }

      @override
      Widget build(BuildContext context) {
        final currentTasks = tasks;
        return Scaffold(
          appBar: AppBar(title: Text(widget.space['name'] ?? 'Partidas')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: addCustomTask,
            icon: const Icon(Icons.add),
            label: const Text('Nueva partida'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: addFromCatalog,
                    icon: const Icon(Icons.library_add),
                    label: const Text('Añadir desde catálogo'),
                  ),
                ),
              ),
              Expanded(
                child: currentTasks.isEmpty
                    ? const Center(child: Text('Este espacio todavía no tiene partidas.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: currentTasks.length,
                        itemBuilder: (context, index) {
                          final task = currentTasks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              title: Text(task['name'] ?? 'Partida',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                '${task['quantity'] ?? '1'} ${task['unit'] ?? 'ud'}'
                                '${(task['description'] ?? '').toString().isNotEmpty ? '\\n${task['description']}' : ''}',
                              ),
                              isThreeLine: (task['description'] ?? '').toString().isNotEmpty,
                              onTap: () => editTask(index),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') editTask(index);
                                  if (value == 'delete') deleteTask(index);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                                  PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                                ],
                              ),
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

