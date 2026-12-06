import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B87),
        ),
        useMaterial3: true,
      ),
      home: const ProjectsPage(),
    );
  }
}

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  List<Map<String, dynamic>> projects = [];

  final categories = {
    'REFORMA': [
      'Baños', 'Cocinas', 'Dormitorios', 'Salones',
      'Pasillos y recibidores', 'Terrazas y balcones',
      'Fachadas', 'Cubiertas y tejados', 'Garajes',
      'Locales comerciales', 'Oficinas', 'Escaleras',
      'Zonas comunes', 'Instalaciones generales',
      'Reforma integral', 'Otros'
    ],
    'CONSTRUCCIÓN': [
      'Vivienda unifamiliar', 'Edificio residencial',
      'Local comercial', 'Oficina', 'Nave industrial',
      'Ampliación de vivienda', 'Garaje', 'Piscina',
      'Cerramientos y vallados', 'Urbanización',
      'Cimentación', 'Estructura', 'Otros'
    ],
    'MANTENIMIENTO': [
      'Fontanería', 'Electricidad', 'Climatización',
      'Calefacción', 'Albañilería', 'Pintura',
      'Carpintería', 'Cerrajería',
      'Cubiertas e impermeabilización', 'Fachadas',
      'Saneamiento y desagües', 'Ascensores',
      'Jardinería', 'Limpieza', 'PCI',
      'Preventivo', 'Correctivo', 'Otros'
    ],
  };

  @override
  void initState() {
    super.initState();
    loadProjects();
  }

  Future<void> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('projects');

    if (data != null) {
      setState(() {
        projects = List<Map<String, dynamic>>.from(
          jsonDecode(data).map(
            (item) => Map<String, dynamic>.from(item),
          ),
        );
      });
    }
  }

  Future<void> saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('projects', jsonEncode(projects));
  }

  Future<void> createProject() async {
    String name = '';
    String type = 'REFORMA';

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Nuevo proyecto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Nombre del proyecto',
                ),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(
                  labelText: 'Tipo de proyecto',
                ),
                items: categories.keys.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) update(() => type = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (name.trim().isEmpty) return;

                setState(() {
                  projects.add({
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'name': name.trim(),
                    'type': type,
                    'spaces': [],
                  });
                });

                saveProjects();
                Navigator.pop(context);
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void deleteProject(int index) {
    setState(() => projects.removeAt(index));
    saveProjects();
  }

  void duplicateProject(int index) {
    final copy = jsonDecode(jsonEncode(projects[index]));
    copy['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    copy['name'] = '${copy['name']} (copia)';

    setState(() => projects.add(Map<String, dynamic>.from(copy)));
    saveProjects();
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
      body: projects.isEmpty
          ? const Center(
              child: Text('Todavía no tienes proyectos'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.construction),
                    ),
                    title: Text(project['name']),
                    subtitle: Text(project['type']),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SpacesPage(
                            project: project,
                            onSave: saveProjects,
                            categories: categories,
                          ),
                        ),
                      );
                      setState(() {});
                      saveProjects();
                    },
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') deleteProject(index);
                        if (value == 'duplicate') duplicateProject(index);
                      },
                      itemBuilder: (_) => const [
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
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: createProject,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proyecto'),
      ),
    );
  }
}

class SpacesPage extends StatefulWidget {
  final Map<String, dynamic> project;
  final Future<void> Function() onSave;
  final Map<String, List<String>> categories;

  const SpacesPage({
    super.key,
    required this.project,
    required this.onSave,
    required this.categories,
  });

  @override
  State<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends State<SpacesPage> {
  List<Map<String, dynamic>> get spaces =>
      List<Map<String, dynamic>>.from(widget.project['spaces']);

  Future<void> addSpaces() async {
    final available = widget.categories[widget.project['type']] ?? [];
    final selected = <String>{};
    final quantities = <String, int>{};

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Seleccionar espacios'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView(
              children: available.map((category) {
                return CheckboxListTile(
                  title: Text(category),
                  value: selected.contains(category),
                  onChanged: (value) {
                    update(() {
                      if (value == true) {
                        selected.add(category);
                        quantities[category] = 1;
                      } else {
                        selected.remove(category);
                      }
                    });
                  },
                  secondary: selected.contains(category)
                      ? SizedBox(
                          width: 65,
                          child: DropdownButton<int>(
                            value: quantities[category] ?? 1,
                            isExpanded: true,
                            items: List.generate(20, (i) => i + 1)
                                .map((n) => DropdownMenuItem(
                                      value: n,
                                      child: Text('$n'),
                                    ))
                                .toList(),
                            onChanged: (n) {
                              if (n != null) {
                                update(() => quantities[category] = n);
                              }
                            },
                          ),
                        )
                      : null,
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  for (final category in selected) {
                    for (int i = 1; i <= (quantities[category] ?? 1); i++) {
                      spaces.add({
                        'name': (quantities[category] ?? 1) > 1
                            ? '$category $i'
                            : category,
                        'tasks': [],
                      });
                    }
                  }
                  widget.project['spaces'] = spaces;
                });
                widget.onSave();
                Navigator.pop(context);
              },
              child: const Text('Añadir'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.project['name'])),
      body: spaces.isEmpty
          ? const Center(child: Text('Añade espacios al proyecto'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: spaces.length,
              itemBuilder: (context, index) {
                final space = spaces[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.meeting_room),
                    title: Text(space['name']),
                    subtitle: Text(
                      '${(space['tasks'] as List).length} partidas',
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TasksPage(
                            space: space,
                            onSave: () {
                              widget.project['spaces'] = spaces;
                              widget.onSave();
                            },
                          ),
                        ),
                      );
                      setState(() {});
                      widget.onSave();
                    },
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() {
                          if (value == 'delete') spaces.removeAt(index);
                          if (value == 'duplicate') {
                            final copy = jsonDecode(jsonEncode(space));
                            copy['name'] = '${space['name']} (copia)';
                            spaces.add(Map<String, dynamic>.from(copy));
                          }
                          widget.project['spaces'] = spaces;
                        });
                        widget.onSave();
                      },
                      itemBuilder: (_) => const [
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
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addSpaces,
        icon: const Icon(Icons.add),
        label: const Text('Añadir espacios'),
      ),
    );
  }
}

class TasksPage extends StatefulWidget {
  final Map<String, dynamic> space;
  final VoidCallback onSave;

  const TasksPage({
    super.key,
    required this.space,
    required this.onSave,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final List<String> catalog = [
    'Demolición',
    'Retirada de escombros',
    'Albañilería',
    'Tabiquería',
    'Pladur',
    'Aislamiento',
    'Fontanería',
    'Electricidad',
    'Iluminación',
    'Pintura',
    'Solado',
    'Alicatado',
    'Falso techo',
    'Carpintería',
    'Puertas',
    'Ventanas',
    'Mobiliario',
    'Sanitarios',
    'Grifería',
    'Limpieza final',
  ];

  List<Map<String, dynamic>> get tasks =>
      List<Map<String, dynamic>>.from(widget.space['tasks']);

  void addTask(String name) {
    setState(() {
      tasks.add({
        'name': name,
        'description': '',
        'unit': 'ud',
        'quantity': '1',
        'length': '',
        'width': '',
        'height': '',
        'observations': '',
      });
      widget.space['tasks'] = tasks;
    });
    widget.onSave();
  }

  void editTask(int index) {
    final task = tasks[index];

    final controllers = {
      'name': TextEditingController(text: task['name']),
      'description': TextEditingController(text: task['description']),
      'quantity': TextEditingController(text: task['quantity']),
      'length': TextEditingController(text: task['length']),
      'width': TextEditingController(text: task['width']),
      'height': TextEditingController(text: task['height']),
      'observations': TextEditingController(text: task['observations']),
    };

    String unit = task['unit'] ?? 'ud';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Medición de partida'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ...['name', 'description'].map((key) => TextField(
                        controller: controllers[key],
                        decoration: InputDecoration(
                          labelText: key == 'name'
                              ? 'Nombre'
                              : 'Descripción',
                        ),
                      )),
                  DropdownButtonFormField<String>(
                    value: unit,
                    decoration: const InputDecoration(labelText: 'Unidad'),
                    items: ['ud', 'm', 'm²', 'm³', 'kg', 'h', 'lote']
                        .map((u) => DropdownMenuItem(
                              value: u,
                              child: Text(u),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) update(() => unit = v);
                    },
                  ),
                  ...['quantity', 'length', 'width', 'height'].map((key) =>
                      TextField(
                        controller: controllers[key],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: {
                            'quantity': 'Cantidad',
                            'length': 'Longitud (m)',
                            'width': 'Anchura (m)',
                            'height': 'Altura (m)',
                          }[key],
                        ),
                      )),
                  TextField(
                    controller: controllers['observations'],
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                for (final key in controllers.keys) {
                  task[key] = controllers[key]!.text;
                }
                task['unit'] = unit;

                if (task['quantity'].toString().isEmpty) {
                  task['quantity'] = '1';
                }

                setState(() {
                  tasks[index] = task;
                  widget.space['tasks'] = tasks;
                });

                widget.onSave();
                Navigator.pop(context);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> chooseTask() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: 500,
        child: ListView(
          children: [
            const ListTile(
              title: Text(
                'Seleccionar partida',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...catalog.map((item) => ListTile(
                  title: Text(item),
                  trailing: const Icon(Icons.add),
                  onTap: () {
                    addTask(item);
                    Navigator.pop(context);
                  },
                )),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Crear partida personalizada'),
              onTap: () async {
                Navigator.pop(context);
                final controller = TextEditingController();

                final name = await showDialog<String>(
                  context: this.context,
                  builder: (context) => AlertDialog(
                    title: const Text('Nueva partida'),
                    content: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la partida',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      
FilledButton(
  onPressed: () => Navigator.pop(context, controller.text.trim()),
  child: const Text('Crear'),
),
],
),
);
if (name != null && name.trim().isNotEmpty) {
  addTask(name.trim());
}
},
),
],
),
),
);
  }
  
