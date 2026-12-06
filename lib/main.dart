
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B87),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: const ProjectsPage(),
    );
  }
}

const Map<String, List<String>> categories = {
  'Reforma': [
    'Baños', 'Cocinas', 'Dormitorios', 'Salones',
    'Pasillos y recibidores', 'Terrazas y balcones',
    'Fachadas', 'Cubiertas y tejados', 'Garajes',
    'Locales comerciales', 'Oficinas', 'Escaleras',
    'Zonas comunes', 'Instalaciones generales',
    'Reforma integral', 'Otros',
  ],
  'Construcción': [
    'Vivienda unifamiliar', 'Edificio residencial',
    'Local comercial', 'Oficina', 'Nave industrial',
    'Ampliación de vivienda', 'Garaje', 'Piscina',
    'Cerramientos y vallados', 'Urbanización',
    'Cimentación', 'Estructura', 'Otros',
  ],
  'Mantenimiento': [
    'Fontanería', 'Electricidad', 'Climatización',
    'Calefacción', 'Albañilería', 'Pintura',
    'Carpintería', 'Cerrajería',
    'Cubiertas e impermeabilización', 'Fachadas',
    'Saneamiento y desagües', 'Ascensores',
    'Jardinería', 'Limpieza', 'PCI',
    'Mantenimiento preventivo',
    'Mantenimiento correctivo', 'Otros',
  ],
};

const Map<String, List<String>> taskCatalog = {
  'Baños': [
    'Demolición de revestimientos',
    'Retirada de sanitarios',
    'Retirada de escombros',
    'Albañilería',
    'Impermeabilización',
    'Alicatado de paredes',
    'Solado de pavimento',
    'Falso techo',
    'Instalación de fontanería',
    'Instalación de desagües',
    'Instalación de inodoro',
    'Instalación de lavabo',
    'Instalación de grifería',
    'Instalación de ducha',
    'Instalación de mampara',
    'Instalación eléctrica',
    'Puntos de luz',
    'Enchufes',
    'Pintura',
    'Limpieza final',
  ],
  'Cocinas': [
    'Demolición',
    'Retirada de mobiliario',
    'Retirada de escombros',
    'Albañilería',
    'Alicatado',
    'Solado',
    'Falso techo',
    'Instalación de fontanería',
    'Tomas de agua',
    'Desagües',
    'Instalación de fregadero',
    'Instalación de grifería',
    'Instalación eléctrica',
    'Enchufes',
    'Puntos de luz',
    'Mobiliario de cocina',
    'Encimera',
    'Electrodomésticos',
    'Pintura',
    'Limpieza final',
  ],
  'Dormitorios': [
    'Demolición',
    'Tabiquería',
    'Pladur',
    'Aislamiento',
    'Falso techo',
    'Instalación eléctrica',
    'Enchufes',
    'Puntos de luz',
    'Pintura',
    'Solado',
    'Rodapié',
    'Puerta',
    'Limpieza final',
  ],
  'Oficinas': [
    'Demolición',
    'Tabiquería',
    'Pladur',
    'Aislamiento acústico',
    'Falso techo',
    'Instalación eléctrica',
    'Iluminación',
    'Enchufes',
    'Cableado de datos',
    'Fontanería',
    'Climatización',
    'Solado',
    'Pintura',
    'Puertas',
    'Limpieza final',
  ],
  'default': [
    'Demolición',
    'Retirada de materiales',
    'Gestión de residuos',
    'Albañilería',
    'Tabiquería',
    'Pladur',
    'Aislamiento',
    'Impermeabilización',
    'Fontanería',
    'Electricidad',
    'Climatización',
    'Pintura',
    'Solado',
    'Revestimientos',
    'Carpintería',
    'Cerrajería',
    'Limpieza final',
  ],
};

const List<String> units = [
  'ud', 'm', 'm²', 'm³', 'kg', 't', 'h', 'día', 'l',
];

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
    final saved = prefs.getString('obra_manager_projects');

    if (saved != null) {
      final decoded = jsonDecode(saved) as List;
      projects = decoded
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'obra_manager_projects',
      jsonEncode(projects),
    );
  }

  Future<void> createProject() async {
    final nameController = TextEditingController();
    String type = 'Reforma';

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nuevo proyecto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del proyecto',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(
                  labelText: 'Tipo de proyecto',
                  border: OutlineInputBorder(),
                ),
                items: categories.keys.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => type = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, {
                  'name': nameController.text.trim(),
                  'type': type,
                });
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();

    if (result == null) return;

    setState(() {
      projects.add({
        'name': result['name'],
        'type': result['type'],
        'spaces': <Map<String, dynamic>>[],
      });
    });

    await saveProjects();
  }

  Future<void> deleteProject(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar proyecto'),
        content: const Text(
          '¿Quieres eliminar este proyecto y todo su contenido?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => projects.removeAt(index));
      await saveProjects();
    }
  }

  Future<void> duplicateProject(int index) async {
    final copy = Map<String, dynamic>.from(
      jsonDecode(jsonEncode(projects[index])),
    );
    copy['name'] = '${copy['name']} (copia)';

    setState(() => projects.add(copy));
    await saveProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OBRA MANAGER',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: createProject,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proyecto'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : projects.isEmpty
              ? const Center(
                  child: Text(
                    'Todavía no tienes proyectos.\nPulsa «Nuevo proyecto» para comenzar.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final spaces = project['spaces'] as List;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.construction),
                        ),
                        title: Text(
                          project['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${project['type']} · ${spaces.length} espacios',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'delete') {
                              deleteProject(index);
                            } else if (value == 'duplicate') {
                              duplicateProject(index);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'duplicate',
                              child: Text('Duplicar'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar'),
                            ),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SpacesPage(
                                project: project,
                                onSave: saveProjects,
                              ),
                            ),
                          );

                          if (!mounted) return;
                          setState(() {});
                          await saveProjects();
                        },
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

  const SpacesPage({
    super.key,
    required this.project,
    required this.onSave,
  });

  @override
  State<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends State<SpacesPage> {
  List<Map<String, dynamic>> get spaces {
    return (widget.project['spaces'] as List)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  List<String> get availableCategories {
    return categories[widget.project['type']] ?? [];
  }

  Future<void> addSpace() async {
    if (availableCategories.isEmpty) return;

    String category = availableCategories.first;
    final nameController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Añadir espacio'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: availableCategories.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => category = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del espacio',
                  hintText: 'Ej. Baño principal',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, {
                  'category': category,
                  'name': nameController.text.trim(),
                });
              },
              child: const Text('Añadir'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();

    if (result == null) return;

    final name = result['name']!.isEmpty
        ? result['category']!
        : result['name']!;

    setState(() {
      final updated = spaces;
      updated.add({
        'category': result['category'],
        'name': name,
        'tasks': <Map<String, dynamic>>[],
      });
      widget.project['spaces'] = updated;
    });

    await widget.onSave();
  }

  Future<void> renameSpace(int index) async {
    final controller = TextEditingController(
      text: spaces[index]['name'],
    );

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar espacio'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text.trim(),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      final updated = spaces;
      updated[index]['name'] = name;
      widget.project['spaces'] = updated;
    });

    await widget.onSave();
  }

  Future<void> removeSpace(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar espacio'),
        content: const Text(
          '¿Quieres eliminar este espacio y sus partidas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        final updated = spaces;
        updated.removeAt(index);
        widget.project['spaces'] = updated;
      });

      await widget.onSave();
    }
  }

  Future<void> showSummary() async {
    final currentSpaces = spaces;
    int totalTasks = 0;

    for (final space in currentSpaces) {
      totalTasks += (space['tasks'] as List).length;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Resumen del proyecto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Proyecto: ${widget.project['name']}'),
            Text('Tipo: ${widget.project['type']}'),
            Text('Espacios: ${currentSpaces.length}'),
            Text('Partidas: $totalTasks'),
            const Divider(),
            ...currentSpaces.map((space) {
              final tasks = space['tasks'] as List;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${space['name']}: ${tasks.length} partidas',
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSpaces = spaces;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project['name']),
        actions: [
          IconButton(
            onPressed: showSummary,
            icon: const Icon(Icons.summarize),
            tooltip: 'Resumen',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addSpace,
        icon: const Icon(Icons.add),
        label: const Text('Añadir espacio'),
      ),
      body: currentSpaces.isEmpty
          ? const Center(
              child: Text('Añade el primer espacio de tu proyecto.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: currentSpaces.length,
              itemBuilder: (context, index) {
                final space = currentSpaces[index];
                final taskCount = (space['tasks'] as List).length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.room),
                    ),
                    title: Text(
                      space['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${space['category']} · $taskCount partidas',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          renameSpace(index);
                        } else if (value == 'delete') {
                          removeSpace(index);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Editar nombre'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Eliminar'),
                        ),
                      ],
                    ),
                                          onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TasksPage(
                              space: space,
                              onSave: widget.onSave,
                            ),
                          ),
                        );

                        if (!mounted) return;

                        setState(() {});
                        await widget.onSave();
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
             
