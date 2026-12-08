import 'package:flutter/material.dart';
    import 'package:shared_preferences/shared_preferences.dart';
    import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';


const String priceApiUrl = 'https://script.google.com/macros/s/AKfycby1Fsy85Sx9AE6Zn2H_Y4l42tcPs8UiX6pZfNH0s7NaiY_tgQ15esAo0GjofsJKt4h9/exec';

String _normalizePriceKey(String value) {
  return value.toLowerCase().trim()
      .replaceAll('á', 'a').replaceAll('é', 'e')
      .replaceAll('í', 'i').replaceAll('ó', 'o')
      .replaceAll('ú', 'u').replaceAll('ü', 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp(r'\\s+'), ' ');
}

double _priceNumber(dynamic value) {
  final text = (value ?? '').toString().trim()
      .replaceAll('€', '').replaceAll(' ', '');
  if (text.isEmpty) return 0;
  final normalized = text.contains(',') && text.contains('.')
      ? text.replaceAll('.', '').replaceAll(',', '.')
      : text.replaceAll(',', '.');
  return double.tryParse(normalized) ?? 0;
}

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

    const Map<String, Map<String, List<String>>> taskCatalogByType = {
      'Reforma': {
        'Trabajos previos y demoliciones': [
          'Protección de zonas y mobiliario', 'Retirada de mobiliario y elementos existentes',
          'Demolición de tabiquería', 'Demolición de alicatados', 'Demolición de pavimentos',
          'Retirada de falsos techos', 'Carga y retirada de escombros'
        ],
        'Albañilería y tabiquería': [
          'Ejecución de tabiquería', 'Formación de rozas', 'Recibido de premarcos',
          'Ayudas de albañilería a instalaciones', 'Reparación de paramentos',
          'Formación de pendientes', 'Regularización de superficies'
        ],
        'Pladur y aislamiento': [
          'Ejecución de tabiques de Pladur', 'Trasdosado autoportante',
          'Falso techo de Pladur', 'Aislamiento térmico', 'Aislamiento acústico',
          'Registros y trampillas'
        ],
        'Fontanería y saneamiento': [
          'Instalación de tuberías de agua fría y caliente', 'Instalación de desagües',
          'Instalación de llaves de corte', 'Colocación de sanitarios',
          'Colocación de griferías', 'Pruebas de funcionamiento y estanqueidad'
        ],
        'Electricidad e iluminación': [
          'Instalación de cableado', 'Instalación de mecanismos',
          'Instalación de puntos de luz', 'Montaje de luminarias',
          'Instalación de cuadro eléctrico', 'Instalación de tomas de datos'
        ],
        'Climatización y ventilación': [
          'Instalación de equipos de climatización', 'Instalación de conductos',
          'Instalación de rejillas y difusores', 'Instalación de ventilación',
          'Puesta en marcha'
        ],
        'Impermeabilización y aislamiento': [
          'Impermeabilización de zonas húmedas', 'Impermeabilización de terrazas',
          'Aislamiento térmico de paramentos', 'Sellado de juntas'
        ],
        'Revestimientos y pavimentos': [
          'Colocación de alicatado', 'Colocación de pavimento',
          'Colocación de rodapié', 'Revestimiento continuo',
          'Colocación de piedra o piezas especiales'
        ],
        'Carpintería y cerrajería': [
          'Instalación de puertas', 'Instalación de ventanas',
          'Montaje de armarios', 'Instalación de herrajes',
          'Fabricación y montaje de elementos metálicos'
        ],
        'Pintura y acabados': [
          'Preparación de superficies', 'Aplicación de imprimación',
          'Pintura de paredes', 'Pintura de techos', 'Esmaltado de carpinterías',
          'Limpieza final de obra'
        ]
      },
      'Construcción': {
        'Trabajos previos y movimiento de tierras': [
          'Replanteo general', 'Desbroce y limpieza del terreno',
          'Excavación en vaciado', 'Excavación de zanjas y pozos',
          'Relleno y compactación', 'Transporte de tierras'
        ],
        'Cimentación y estructura': [
          'Hormigón de limpieza', 'Ejecución de zapatas', 'Ejecución de losas',
          'Ejecución de muros de contención', 'Pilares de hormigón armado',
          'Vigas de hormigón armado', 'Forjados', 'Estructura metálica'
        ],
        'Saneamiento y red enterrada': [
          'Red enterrada de saneamiento', 'Arquetas', 'Pozos de registro',
          'Acometida a red general', 'Drenaje perimetral', 'Pruebas de la red'
        ],
        'Albañilería y cerramientos': [
          'Fábrica de ladrillo', 'Bloque de hormigón', 'Cerramiento de fachada',
          'Tabiquería interior', 'Recibidos y ayudas', 'Formación de huecos'
        ],
        'Cubiertas e impermeabilización': [
          'Formación de pendientes', 'Impermeabilización de cubierta',
          'Aislamiento de cubierta', 'Colocación de teja o acabado',
          'Remates y encuentros'
        ],
        'Fontanería y saneamiento': [
          'Red de abastecimiento', 'Red interior de fontanería',
          'Red de evacuación', 'Montaje de aparatos sanitarios',
          'Pruebas de presión y estanqueidad'
        ],
        'Electricidad y telecomunicaciones': [
          'Canalizaciones eléctricas', 'Cableado y circuitos',
          'Cuadros eléctricos', 'Mecanismos y tomas', 'Iluminación',
          'Infraestructura de telecomunicaciones'
        ],
        'Climatización y ventilación': [
          'Instalación de climatización', 'Instalación de aerotermia',
          'Red de conductos', 'Ventilación y extracción', 'Puesta en marcha'
        ],
        'Carpinterías y cerrajería': [
          'Carpintería exterior', 'Carpintería interior', 'Vidrios y acristalamientos',
          'Cerrajería', 'Barandillas y protecciones'
        ],
        'Acabados y urbanización': [
          'Recrecidos y nivelaciones', 'Pavimentos interiores',
          'Revestimientos interiores', 'Falsos techos', 'Pinturas',
          'Aceras y pavimentos exteriores', 'Jardinería y remates exteriores'
        ]
      },
      'Mantenimiento': {
        'Inspecciones y revisiones': [
          'Inspección visual del estado general', 'Revisión de elementos de seguridad',
          'Comprobación de funcionamiento', 'Elaboración de informe de incidencias'
        ],
        'Mantenimiento preventivo': [
          'Limpieza técnica de equipos', 'Engrase y lubricación',
          'Ajuste de mecanismos', 'Sustitución preventiva de componentes',
          'Comprobación de parámetros de funcionamiento'
        ],
        'Mantenimiento correctivo y reparaciones': [
          'Localización de avería', 'Reparación de elemento deteriorado',
          'Sustitución de componente', 'Reparación de acabados',
          'Reposición de elementos dañados'
        ],
        'Fontanería y saneamiento': [
          'Reparación de fuga', 'Sustitución de grifería',
          'Desatasco de desagüe', 'Reparación de cisterna',
          'Limpieza de arquetas', 'Revisión de bombas'
        ],
        'Electricidad e iluminación': [
          'Revisión de cuadro eléctrico', 'Sustitución de mecanismos',
          'Sustitución de luminarias', 'Reparación de circuito',
          'Comprobación de protecciones'
        ],
        'Climatización y calefacción': [
          'Revisión de equipo', 'Limpieza de filtros',
          'Limpieza de unidades interiores y exteriores', 'Revisión de conductos',
          'Comprobación de rendimiento'
        ],
        'Albañilería y pintura': [
          'Reparación de grietas', 'Reparación de revestimientos',
          'Reposición de piezas', 'Reparación de pavimento',
          'Pintura de mantenimiento'
        ],
        'Cubiertas y fachadas': [
          'Revisión de cubierta', 'Reparación de impermeabilización',
          'Sellado de juntas', 'Reparación de fachada',
          'Limpieza de canalones y bajantes'
        ],
        'Carpintería y cerrajería': [
          'Ajuste de puertas y ventanas', 'Sustitución de cerraduras',
          'Reparación de persianas', 'Reparación de herrajes'
        ],
        'Limpieza y zonas exteriores': [
          'Limpieza de zonas comunes', 'Limpieza de canalones',
          'Mantenimiento de jardinería', 'Retirada de residuos'
        ],
        'Protección contra incendios (PCI)': [
          'Revisión de extintores', 'Revisión de alumbrado de emergencia',
          'Comprobación de señalización', 'Revisión de puertas cortafuegos'
        ]
      }
    };



String _normalizedTaskName(dynamic value) =>
    (value ?? '').toString().toLowerCase().trim();

String _defaultTaskUnit(String name) {
  final n = _normalizedTaskName(name);
  const areaConcepts = [
    'demolición de alicatados', 'demolicion de alicatados',
    'demolición de alicatado', 'demolicion de alicatado',
    'demolición de pavimentos', 'demolicion de pavimentos',
    'colocación de alicatado', 'colocacion de alicatado',
    'colocación de alicatados', 'colocacion de alicatados',
    'colocación de pavimento', 'colocacion de pavimento',
    'pintura de paredes', 'pintura de techos',
    'demolición de tabiquería', 'demolicion de tabiqueria',
  ];
  return areaConcepts.any((concept) => n.contains(concept)) ? 'm²' : 'ud';
}

String _effectiveTaskUnit(Map<String, dynamic> task) {
  final stored = task['unit']?.toString() ?? '';
  if (stored.isNotEmpty && stored != 'ud') return stored;
  return _defaultTaskUnit(task['name']?.toString() ?? '');
}

double _spaceAreaForTask(Map<String, dynamic> space, String taskName) {
  final m = Map<String, dynamic>.from(space['measurements'] as Map? ?? {});
  double n(dynamic v) => double.tryParse((v ?? '').toString().replaceAll(',', '.')) ?? 0;
  final l = n(m['length']);
  final w = n(m['width']);
  final h = n(m['height']);
  if (l <= 0 || w <= 0) return 0;
  final name = _normalizedTaskName(taskName);
  final isWalls = name.contains('pared') || name.contains('alicatado') ||
      name.contains('tabiquer') || name.contains('paramento') ||
      name.contains('fachada');
  if (isWalls) return h > 0 ? 2 * (l + w) * h : 0;
  return l * w;
}

double _pdfTaskQuantity(Map<String, dynamic> task, Map<String, dynamic> space) {
  final measurements = (task['measurements'] as List? ?? [])
      .map((item) => Map<String, dynamic>.from(item as Map)).toList();
  final unit = _effectiveTaskUnit(task);
  if (measurements.isNotEmpty) {
    return measurements.fold<double>(0, (sum, item) {
      double n(dynamic v) => double.tryParse((v ?? '').toString().replaceAll(',', '.')) ?? 0;
      final l = n(item['length']), w = n(item['width']), h = n(item['height']), q = n(item['quantity']);
      if (unit == 'm²') return sum + (l > 0 && w > 0 ? l * w : q);
      if (unit == 'm³') return sum + (l > 0 && w > 0 && h > 0 ? l * w * h : q);
      if (unit == 'm') return sum + (l > 0 ? l : q);
      return sum + (q > 0 ? q : 1);
    });
  }
  if (unit == 'm²') {
    final area = _spaceAreaForTask(space, task['name']?.toString() ?? '');
    if (area > 0) return area;
  }
  return (double.tryParse((task['quantity'] ?? '1').toString().replaceAll(',', '.')) ?? 1).clamp(0,
                                                                            double.infinity).toDouble();
}

Future<Uint8List> _buildBudgetPdf(
    Map<String, dynamic> project, PdfPageFormat format) async {
  final pdf = pw.Document();
  final config = Map<String, dynamic>.from(project['budgetConfig'] as Map? ?? {});
  double number(dynamic value) =>
      double.tryParse((value ?? '').toString().replaceAll(',', '.')) ?? 0;
  double quantity(Map<String, dynamic> task, Map<String, dynamic> space) =>
      _pdfTaskQuantity(task, space);

  final profitRate = number(config['profit'] ?? '15');
  final ivaRate = number(config['iva'] ?? '21');
  final tableRows = <List<String>>[];
  double directSubtotal = 0;
  final spaces = (project['spaces'] as List? ?? []);
  for (final rawSpace in spaces) {
    final space = Map<String, dynamic>.from(rawSpace as Map);
    tableRows.add(['${space['name'] ?? 'Espacio'}', '', '', '', '']);
    final tasks = (space['tasks'] as List? ?? []);
    for (final rawTask in tasks) {
      final task = Map<String, dynamic>.from(rawTask as Map);
      if (task['isGroup'] == true) {
        final children = (task['subtasks'] as List? ?? []);
        for (final rawChild in children) {
          final child = Map<String, dynamic>.from(rawChild as Map);
          final unit = _effectiveTaskUnit(child);
          final qty = quantity(child, space);
          final basePrice = number(child['unitPrice']);
          final price = double.parse((basePrice * (1 + profitRate / 100)).toStringAsFixed(2));
          final amount = qty * price;
          directSubtotal += amount;
          var description = (child['description'] ?? '').toString();
          final measurements = (child['measurements'] as List? ?? []);
          if (measurements.isNotEmpty) {
            final labels = measurements.map((m) {
              final item = Map<String, dynamic>.from(m as Map);
              final label = (item['name'] ?? '').toString();
              final l = (item['length'] ?? '').toString();
              final w = (item['width'] ?? '').toString();
              final h = (item['height'] ?? '').toString();
              return [label, l.isNotEmpty ? 'L:$l' : '', w.isNotEmpty ? 'A:$w' : '',
                h.isNotEmpty ? 'H:$h' : ''].where((v) => v.isNotEmpty).join(' ');
            }).join('; ');
            description = [description, labels].where((v) => v.isNotEmpty).join(' · ');
          }
          tableRows.add([
            '${task['name'] ?? 'Partida'} / ${child['name'] ?? 'Subpartida'}${description.isEmpty ? '' : '\n$description'}',
            unit, qty.toStringAsFixed(2), price.toStringAsFixed(2),
            amount.toStringAsFixed(2)
          ]);
        }
      } else {
        final unit = _effectiveTaskUnit(task);
        final qty = quantity(task, space);
        final basePrice = number(task['unitPrice']);
        final price = double.parse((basePrice * (1 + profitRate / 100)).toStringAsFixed(2));
        final amount = qty * price;
        directSubtotal += amount;
        tableRows.add([
          (task['name'] ?? 'Partida').toString(), unit, qty.toStringAsFixed(2),
          price.toStringAsFixed(2), amount.toStringAsFixed(2)
        ]);
      }
    }
  }

  final taxable = directSubtotal;
  final ivaAmount = taxable * ivaRate / 100;
  final total = taxable + ivaAmount;
  String money(double value) => '${value.toStringAsFixed(2)} €';

  pdf.addPage(pw.MultiPage(
    pageFormat: format,
    margin: const pw.EdgeInsets.all(32),
    build: (context) => [
      pw.Text('PRESUPUESTO', style: pw.TextStyle(
        fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 5),
      pw.Text((project['name'] ?? 'Proyecto').toString(),
        style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 14),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('EMPRESA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text((config['company'] ?? '').toString()),
          pw.Text((config['companyTaxId'] ?? '').toString()),
          pw.Text((config['companyAddress'] ?? '').toString()),
          pw.Text((config['companyPhone'] ?? '').toString()),
          pw.Text((config['companyEmail'] ?? '').toString()),
        ])),
        pw.SizedBox(width: 20),
        pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('CLIENTE', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text((config['client'] ?? '').toString()),
          pw.Text((config['clientTaxId'] ?? '').toString()),
          pw.Text((config['clientAddress'] ?? '').toString()),
        ])),
      ]),
      pw.SizedBox(height: 18),
      pw.TableHelper.fromTextArray(
        headers: ['Concepto', 'Ud.', 'Medición', 'Precio unit.', 'Importe'],
        data: tableRows,
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
        cellStyle: const pw.TextStyle(fontSize: 7),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
        cellAlignment: pw.Alignment.centerLeft,
        columnWidths: {
          0: const pw.FlexColumnWidth(4),
          1: const pw.FlexColumnWidth(0.7),
          2: const pw.FlexColumnWidth(1),
          3: const pw.FlexColumnWidth(1.2),
          4: const pw.FlexColumnWidth(1.2),
        },
      ),
      pw.SizedBox(height: 16),
      pw.Align(alignment: pw.Alignment.centerRight, child: pw.Container(
        width: 220,
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [pw.Text('Base imponible'), pw.Text(money(taxable))]),
          pw.Divider(),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [pw.Text('IVA (${ivaRate.toStringAsFixed(2)}%)'),
              pw.Text(money(ivaAmount))]),
          pw.Divider(),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [pw.Text('TOTAL', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(money(total), style: pw.TextStyle(fontWeight: pw.FontWeight.bold))]),
        ]),
      )),
      pw.SizedBox(height: 24),
    ],
    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('Página ${context.pageNumber} de ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8)),
    ),
  ));
  return pdf.save();
}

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

      Map<String, dynamic> get _budgetConfig =>
          Map<String, dynamic>.from(widget.project['budgetConfig'] as Map? ?? {
            'company': '', 'companyTaxId': '', 'companyAddress': '',
            'companyPhone': '', 'companyEmail': '', 'client': '',
            'clientTaxId': '', 'clientAddress': '', 'iva': '21', 'profit': '15'
          });


      bool syncingPrices = false;

      Future<void> syncPricesFromSheet() async {
        if (syncingPrices) return;
        setState(() => syncingPrices = true);
        try {
          final response = await http.get(Uri.parse(priceApiUrl))
              .timeout(const Duration(seconds: 30));
          if (response.statusCode != 200) {
            throw Exception('Respuesta HTTP ${response.statusCode}');
          }
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          if (decoded['correcto'] != true) {
            throw Exception(decoded['error']?.toString() ?? 'No se pudo leer Google Sheets');
          }

          final priceMap = <String, Map<String, dynamic>>{};
          final sheets = (decoded['hojas'] as List? ?? []);
          for (final rawSheet in sheets) {
            final sheet = Map<String, dynamic>.from(rawSheet as Map);
            final rows = (sheet['datos'] as List? ?? []);
            if (rows.length < 2) continue;
            final headers = (rows.first as List).map((v) => v.toString().trim()).toList();
            int col(String name) => headers.indexWhere(
                (h) => _normalizePriceKey(h) == _normalizePriceKey(name));
            final typeCol = col('Tipo de proyecto');
            final nameCol = col('Subpartida / concepto');
            final unitCol = col('Unidad');
            final priceCol = col('Precio referencia (€/ud)');
            final statusCol = col('Estado del precio');
            final dateCol = col('Fecha de consulta');
            final zoneCol = col('Zona de referencia');
            final sourceCol = headers.indexWhere((h) =>
                _normalizePriceKey(h).contains('fuente') ||
                _normalizePriceKey(h).contains('url'));
            if (typeCol < 0 || nameCol < 0 || priceCol < 0) continue;

            for (final rawRow in rows.skip(1)) {
              final row = rawRow as List;
              if (row.length <= [typeCol, nameCol, priceCol].reduce((a,b) => a > b ? a : b)) continue;
              final type = row[typeCol].toString().trim();
              final name = row[nameCol].toString().trim();
              final price = _priceNumber(row[priceCol]);
              if (type.isEmpty || name.isEmpty || price <= 0) continue;
              final key = '${_normalizePriceKey(type)}|${_normalizePriceKey(name)}';
              priceMap[key] = {
                'price': price,
                'unit': unitCol >= 0 && row.length > unitCol ? row[unitCol].toString() : '',
                'status': statusCol >= 0 && row.length > statusCol ? row[statusCol].toString() : '',
                'date': dateCol >= 0 && row.length > dateCol ? row[dateCol].toString() : '',
                'zone': zoneCol >= 0 && row.length > zoneCol ? row[zoneCol].toString() : '',
                'source': sourceCol >= 0 && row.length > sourceCol ? row[sourceCol].toString() : '',
              };
            }
          }
          if (priceMap.isEmpty) {
            throw Exception('No encontré precios válidos. Revisa los encabezados de las pestañas.');
          }

          var updatedCount = 0;
          var preservedCount = 0;
          final projectType = widget.project['type']?.toString() ?? '';
          final currentSpaces = (widget.project['spaces'] as List? ?? []);
          for (var spaceIndex = 0; spaceIndex < currentSpaces.length; spaceIndex++) {
            final space = Map<String, dynamic>.from(currentSpaces[spaceIndex] as Map);
            final rawTasks = (space['tasks'] as List? ?? []);
            final updatedTasks = <Map<String, dynamic>>[];
            for (final rawTask in rawTasks) {
              final task = Map<String, dynamic>.from(rawTask as Map);
              if (task['isGroup'] == true) {
                final children = (task['subtasks'] as List? ?? []);
                final updatedChildren = <Map<String, dynamic>>[];
                for (final rawChild in children) {
                  final child = Map<String, dynamic>.from(rawChild as Map);
                  final key = '${_normalizePriceKey(projectType)}|${_normalizePriceKey(child['name']?.toString() ?? '')}';
                  final found = priceMap[key];
                  if (found != null) {
                    final currentPrice = _priceNumber(child['unitPrice']);
                    final isSheetPrice = child['priceSource'] == 'Google Sheets';
                    if (currentPrice <= 0 || isSheetPrice) {
                      child['unitPrice'] = (found['price'] as double).toStringAsFixed(2);
                      child['priceSource'] = 'Google Sheets';
                      child['priceStatus'] = found['status'];
                      child['priceDate'] = found['date'];
                      child['priceZone'] = found['zone'];
                      child['priceSourceUrl'] = found['source'];
                      updatedCount++;
                    } else {
                      preservedCount++;
                    }
                  }
                  updatedChildren.add(child);
                }
                task['subtasks'] = updatedChildren;
              } else {
                final key = '${_normalizePriceKey(projectType)}|${_normalizePriceKey(task['name']?.toString() ?? '')}';
                final found = priceMap[key];
                if (found != null) {
                  final currentPrice = _priceNumber(task['unitPrice']);
                  final isSheetPrice = task['priceSource'] == 'Google Sheets';
                  if (currentPrice <= 0 || isSheetPrice) {
                    task['unitPrice'] = (found['price'] as double).toStringAsFixed(2);
                    task['priceSource'] = 'Google Sheets';
                    task['priceStatus'] = found['status'];
                    task['priceDate'] = found['date'];
                    task['priceZone'] = found['zone'];
                    task['priceSourceUrl'] = found['source'];
                    updatedCount++;
                  } else {
                    preservedCount++;
                  }
                }
              }
              updatedTasks.add(task);
            }
            space['tasks'] = updatedTasks;
            currentSpaces[spaceIndex] = space;
          }
          widget.project['spaces'] = currentSpaces;

          widget.project['lastPriceSync'] = DateTime.now().toIso8601String();
          await widget.onSave();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Sincronización lista: $updatedCount precios actualizados'
                '${preservedCount > 0 ? ' · $preservedCount precios manuales respetados' : ''}.'),
            duration: const Duration(seconds: 5),
          ));
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('No se pudieron actualizar los precios: $error'),
              duration: const Duration(seconds: 6),
            ));
          }
        } finally {
          if (mounted) setState(() => syncingPrices = false);
        }
      }

      Future<void> editBudgetConfig() async {
        final config = _budgetConfig;
        final fields = <String, TextEditingController>{
          'company': TextEditingController(text: config['company']?.toString() ?? ''),
          'companyTaxId': TextEditingController(text: config['companyTaxId']?.toString() ?? ''),
          'companyAddress': TextEditingController(text: config['companyAddress']?.toString() ?? ''),
          'companyPhone': TextEditingController(text: config['companyPhone']?.toString() ?? ''),
          'companyEmail': TextEditingController(text: config['companyEmail']?.toString() ?? ''),
          'client': TextEditingController(text: config['client']?.toString() ?? ''),
          'clientTaxId': TextEditingController(text: config['clientTaxId']?.toString() ?? ''),
          'clientAddress': TextEditingController(text: config['clientAddress']?.toString() ?? ''),
          'iva': TextEditingController(text: config['iva']?.toString() ?? '21'),
          'profit': TextEditingController(text: config['profit']?.toString() ?? '15'),
        };
        final saved = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Configuración del presupuesto'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(alignment: Alignment.centerLeft,
                      child: Text('Datos de empresa', style: TextStyle(fontWeight: FontWeight.bold))),
                    _configField(fields['company']!, 'Nombre de empresa'),
                    _configField(fields['companyTaxId']!, 'NIF / CIF'),
                    _configField(fields['companyAddress']!, 'Dirección'),
                    _configField(fields['companyPhone']!, 'Teléfono'),
                    _configField(fields['companyEmail']!, 'Correo electrónico'),
                    const SizedBox(height: 8),
                    const Align(alignment: Alignment.centerLeft,
                      child: Text('Datos del cliente', style: TextStyle(fontWeight: FontWeight.bold))),
                    _configField(fields['client']!, 'Nombre del cliente'),
                    _configField(fields['clientTaxId']!, 'NIF / CIF del cliente'),
                    _configField(fields['clientAddress']!, 'Dirección del cliente'),
                    const SizedBox(height: 8),
                    const Align(alignment: Alignment.centerLeft,
                      child: Text('Impuestos y beneficio', style: TextStyle(fontWeight: FontWeight.bold))),
                    _configField(fields['profit']!, 'Beneficio de empresa (%)', number: true),
                    _configField(fields['iva']!, 'IVA (%)', number: true),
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
        );
        if (saved == true) {
          widget.project['budgetConfig'] = {
            for (final entry in fields.entries) entry.key: entry.value.text.trim(),
          };
          await widget.onSave();
          if (mounted) setState(() {});
        }
        for (final controller in fields.values) {
          controller.dispose();
        }
      }

      Widget _configField(TextEditingController controller, String label,
          {bool number = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: controller,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        ),
      );
        Future<void> generateBudgetPdf() async {
        await Printing.layoutPdf(
          onLayout: (format) => _buildBudgetPdf(widget.project, format),
          name: 'Presupuesto_${(widget.project['name'] ?? 'Obra').toString().replaceAll(' ', '_')}.pdf',
        );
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
          appBar: AppBar(
            title: Text(widget.project['name'] ?? 'Espacios'),
            actions: [
              IconButton(
                tooltip: 'Sincronizar precios de Google Sheets',
                onPressed: syncingPrices ? null : syncPricesFromSheet,
                icon: syncingPrices
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync),
              ),
              IconButton(
                tooltip: 'Configurar presupuesto',
                onPressed: editBudgetConfig,
                icon: const Icon(Icons.tune),
              ),
              IconButton(
                tooltip: 'Generar presupuesto PDF',
                onPressed: generateBudgetPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
              ),
            ],
          ),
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
                                profitRate: double.tryParse(((widget.project['budgetConfig'] as Map?)?['profit'] ?? '15').toString().replaceAll(',', '.')) ?? 15,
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
      final double profitRate;
      final Future<void> Function() onSave;

      const TasksPage({
        super.key,
        required this.space,
          required this.projectType,
        required this.profitRate,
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

      Map<String, dynamic> _newSubtask(String name) => {
        'name': name, 'description': '', 'unit': _defaultTaskUnit(name), 'quantity': '1',
        'unitPrice': '0', 'measurements': <Map<String, dynamic>>[],
        'length': '', 'width': '', 'height': '', 'observations': ''
      };

      double _number(dynamic value) =>
          double.tryParse((value ?? '').toString().replaceAll(',', '.')) ?? 0;

      double _priceWithProfit(dynamic basePrice) =>
          double.parse((_number(basePrice) * (1 + widget.profitRate / 100)).toStringAsFixed(2));

      double _measurementValue(Map<String, dynamic> measurement, String unit) {
        final length = _number(measurement['length']);
        final width = _number(measurement['width']);
        final height = _number(measurement['height']);
        final count = _number(measurement['quantity']);
        if (unit == 'm²') {
          return length > 0 && width > 0 ? length * width : count;
        }
        if (unit == 'm³') {
          return length > 0 && width > 0 && height > 0
              ? length * width * height : count;
        }
        if (unit == 'm') return length > 0 ? length : count;
        return count > 0 ? count : 1;
      }

      String _taskUnit(Map<String, dynamic> task) => _effectiveTaskUnit(task);

      double _taskQuantity(Map<String, dynamic> task) {
        final measurements = (task['measurements'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item as Map)).toList();
        final unit = _taskUnit(task);
        if (measurements.isNotEmpty) {
          return measurements.fold<double>(
            0, (sum, item) => sum + _measurementValue(item, unit));
        }
        if (unit == 'm²') {
          final generalArea = _spaceAreaForTask(
              widget.space, task['name']?.toString() ?? '');
          if (generalArea > 0) return generalArea;
        }
        return _number(task['quantity']).clamp(0, double.infinity).toDouble();
      }

      Future<List<Map<String, dynamic>>?> _editMeasurements(
          List<dynamic> existing, String taskName, String unit) async {
        final rows = <Map<String, TextEditingController>>[];
        for (final item in existing) {
          final data = Map<String, dynamic>.from(item as Map);
          rows.add({
            'name': TextEditingController(text: data['name']?.toString() ?? ''),
            'length': TextEditingController(text: data['length']?.toString() ?? ''),
            'width': TextEditingController(text: data['width']?.toString() ?? ''),
            'height': TextEditingController(text: data['height']?.toString() ?? ''),
            'quantity': TextEditingController(text: data['quantity']?.toString() ?? ''),
          });
        }

        void addRow() => rows.add({
          'name': TextEditingController(),
          'length': TextEditingController(),
          'width': TextEditingController(),
          'height': TextEditingController(),
          'quantity': TextEditingController(),
        });

        final result = await showDialog<List<Map<String, dynamic>>>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text('Mediciones · $taskName'),
              content: SizedBox(
                width: double.maxFinite,
                height: 440,
                child: Column(
                  children: [
                    Text('Añade solo las mediciones que necesites. '
                        'Puedes dejar una única medición general o dividir por paredes, zonas, etc.'),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text('Medición ${index + 1}',
                                          style: const TextStyle(fontWeight: FontWeight.bold))),
                                      IconButton(
                                        tooltip: 'Eliminar medición',
                                        onPressed: () => setDialogState(() {
                                          final removed = rows.removeAt(index);
                                          for (final controller in removed.values) {
                                            controller.dispose();
                                          }
                                        }),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                  _field(row['name']!, 'Nombre (ej. Pared 1)'),
                                  Row(children: [
                                    Expanded(child: _field(row['length']!, 'Largo (m)', number: true)),
                                    const SizedBox(width: 8),
                                    Expanded(child: _field(row['width']!,
                                        unit == 'm²' ? 'Ancho/alto (m)' : 'Ancho (m)', number: true)),
                                  ]),
                                  if (unit == 'm³')
                                    _field(row['height']!, 'Altura (m)', number: true),
                                  _field(row['quantity']!, 'Cantidad manual (si no calculas por dimensiones)',
                                      number: true),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setDialogState(addRow),
                        icon: const Icon(Icons.add),
                        label: const Text('Añadir otra medición'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar')),
                TextButton(onPressed: () => Navigator.pop(context, <Map<String, dynamic>>[]),
                    child: const Text('Quitar todas')),
                FilledButton(
                  onPressed: () => Navigator.pop(context, [
                    for (final row in rows)
                      {
                        for (final entry in row.entries)
                          entry.key: entry.value.text.trim(),
                      }
                  ]),
                  child: const Text('Guardar mediciones'),
                ),
              ],
            ),
          ),
        );

        for (final row in rows) {
          for (final controller in row.values) {
            controller.dispose();
          }
        }
        return result;
      }

      String _measurementLabel(Map<String, dynamic> task) {
        final list = (task['measurements'] as List? ?? []);
        if (list.isEmpty) return 'Sin mediciones adicionales';
        final unit = _taskUnit(task);
        final total = _taskQuantity(task);
        return '${list.length} mediciones · ${total.toStringAsFixed(2)} $unit';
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
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nombre de la partida'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
                  child: const Text('Crear partida')),
            ],
          ),
        );
        controller.dispose();
        if (name == null || name.isEmpty) return;
        final updated = tasks;
        updated.add({
          'name': name,
          'isGroup': true,
          'subtasks': <Map<String, dynamic>>[],
        });
        await updateTasks(updated);
      }

      Future<void> addSubtask(int groupIndex) async {
        final controller = TextEditingController();
        final name = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Nueva subpartida'),
            content: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nombre de la subpartida'),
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
        final group = Map<String, dynamic>.from(updated[groupIndex]);
        final children = (group['subtasks'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item as Map)).toList();
        children.add(_newSubtask(name));
        group['subtasks'] = children;
        updated[groupIndex] = group;
        await updateTasks(updated);
      }

      Future<void> addFromCatalog() async {
        final catalog = taskCatalogByType[widget.projectType] ??
            taskCatalogByType['Reforma']!;
        final searchController = TextEditingController();
        final selected = <String, Set<String>>{};
        final result = await showDialog<Map<String, List<String>>>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) {
              final query = searchController.text.trim().toLowerCase();
              final filtered = <MapEntry<String, String>>[];
              for (final entry in catalog.entries) {
                for (final subtask in entry.value) {
                  if (query.isEmpty || subtask.toLowerCase().contains(query)) {
                    filtered.add(MapEntry(entry.key, subtask));
                  }
                }
              }
              return AlertDialog(
                title: const Text('Buscar partidas y subpartidas'),
                content: SizedBox(
                  width: double.maxFinite,
                  height: 470,
                  child: Column(
                    children: [
                      TextField(
                        controller: searchController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Buscar, por ejemplo: pintura',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    searchController.clear();
                                    setDialogState(() {});
                                  },
                                ),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (_) => setDialogState(() {}),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(child: Text('No se encontraron subpartidas.'))
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  final isSelected = selected[item.key]?.contains(item.value) ?? false;
                                  return CheckboxListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(item.value),
                                    subtitle: Text(item.key,
                                        style: Theme.of(context).textTheme.bodySmall),
                                    value: isSelected,
                                    onChanged: (value) {
                                      setDialogState(() {
                                        final group = selected.putIfAbsent(
                                            item.key, () => <String>{});
                                        if (value == true) {
                                          group.add(item.value);
                                        } else {
                                          group.remove(item.value);
                                          if (group.isEmpty) selected.remove(item.key);
                                        }
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('${selected.values.fold<int>(0, (sum, set) => sum + set.length)} seleccionadas'),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar')),
                  FilledButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () => Navigator.pop(context, {
                            for (final entry in selected.entries)
                              entry.key: entry.value.toList()
                          }),
                    child: const Text('Añadir seleccionadas'),
                  ),
                ],
              );
            },
          ),
        );
        searchController.dispose();
        if (result == null || result.isEmpty) return;
        final updated = tasks;
        for (final entry in result.entries) {
          final existingIndex = updated.indexWhere((item) =>
              item['isGroup'] == true && item['name'] == entry.key);
          final group = existingIndex >= 0
              ? Map<String, dynamic>.from(updated[existingIndex])
              : <String, dynamic>{
                  'name': entry.key,
                  'isGroup': true,
                  'subtasks': <Map<String, dynamic>>[],
                };
          final children = (group['subtasks'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item as Map)).toList();
          for (final name in entry.value) {
            if (!children.any((item) => item['name'] == name)) {
              children.add(_newSubtask(name));
            }
          }
          group['subtasks'] = children;
          if (existingIndex >= 0) {
            updated[existingIndex] = group;
          } else {
            updated.add(group);
          }
        }
        await updateTasks(updated);
      }

      Future<void> editSpaceMeasurements() async {
        final measurements = Map<String, dynamic>.from(
            widget.space['measurements'] as Map? ?? {});
        final controllers = <String, TextEditingController>{
          'length': TextEditingController(text: measurements['length']?.toString() ?? ''),
          'width': TextEditingController(text: measurements['width']?.toString() ?? ''),
          'height': TextEditingController(text: measurements['height']?.toString() ?? ''),
        };
        final saved = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Medidas de ${widget.space['name'] ?? 'este espacio'}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Introduce las dimensiones generales del espacio en metros.'),
                  const SizedBox(height: 12),
                  _field(controllers['length']!, 'Largo (m)', number: true),
                  _field(controllers['width']!, 'Ancho (m)', number: true),
                  _field(controllers['height']!, 'Altura (m)', number: true),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(context, true),
                  child: const Text('Guardar medidas')),
            ],
          ),
        );
        if (saved == true) {
          widget.space['measurements'] = {
            for (final entry in controllers.entries) entry.key: entry.value.text.trim(),
          };
          await widget.onSave();
          if (mounted) setState(() {});
        }
        for (final controller in controllers.values) {
          controller.dispose();
        }
      }

      String _measurementSummary() {
        final m = widget.space['measurements'] as Map?;
        if (m == null) return 'Sin medidas registradas';
        final l = double.tryParse((m['length'] ?? '').toString().replaceAll(',', '.'));
        final w = double.tryParse((m['width'] ?? '').toString().replaceAll(',', '.'));
        final h = double.tryParse((m['height'] ?? '').toString().replaceAll(',', '.'));
        final parts = <String>[];
        if (l != null && l > 0) parts.add('Largo: ${m['length']} m');
        if (w != null && w > 0) parts.add('Ancho: ${m['width']} m');
        if (h != null && h > 0) parts.add('Altura: ${m['height']} m');
        if (l != null && l > 0 && w != null && w > 0) {
          parts.add('Superficie: ${(l * w).toStringAsFixed(2)} m²');
          if (h != null && h > 0) {
            parts.add('Volumen: ${(l * w * h).toStringAsFixed(2)} m³');
          }
        }
        return parts.isEmpty ? 'Sin medidas registradas' : parts.join(' · ');
      }

      Future<void> editSubtask(int groupIndex, int subtaskIndex) async {
        final updated = tasks;
        final group = Map<String, dynamic>.from(updated[groupIndex]);
        final children = (group['subtasks'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item as Map)).toList();
        final task = Map<String, dynamic>.from(children[subtaskIndex]);
        final controllers = <String, TextEditingController>{
          'name': TextEditingController(text: task['name']?.toString() ?? ''),
          'description': TextEditingController(text: task['description']?.toString() ?? ''),
          'quantity': TextEditingController(text: task['quantity']?.toString() ?? '1'),
          'unitPrice': TextEditingController(text: task['unitPrice']?.toString() ?? '0'),
          'length': TextEditingController(text: task['length']?.toString() ?? ''),
          'width': TextEditingController(text: task['width']?.toString() ?? ''),
          'height': TextEditingController(text: task['height']?.toString() ?? ''),
          'observations': TextEditingController(text: task['observations']?.toString() ?? ''),
        };
        String unit = _effectiveTaskUnit(task);
        final saved = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
                title: const Text('Datos de la subpartida'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _field(controllers['name']!, 'Nombre de la subpartida'),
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
                      _field(controllers['quantity']!, 'Cantidad manual', number: true),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: controllers['unitPrice'],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setDialogState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Precio unitario sin beneficio (€)',
                            border: OutlineInputBorder(), isDense: true,
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Precio unitario con beneficio incluido',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('${_priceWithProfit(controllers['unitPrice']!.text).toStringAsFixed(2)} €/${unit}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Beneficio de empresa: ${widget.profitRate.toStringAsFixed(2)}%',
                              style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await _editMeasurements(
                            task['measurements'] as List? ?? [],
                            task['name']?.toString() ?? 'Subpartida', unit);
                          if (result != null) {
                            task['measurements'] = result;
                            setDialogState(() {});
                          }
                        },
                        icon: const Icon(Icons.straighten),
                        label: Text('Mediciones: ${(task['measurements'] as List? ?? []).length} · ${_measurementLabel(task)}'),
                      ),
                      const SizedBox(height: 8),
                      const Align(alignment: Alignment.centerLeft,
                          child: Text('Dimensiones antiguas (compatibilidad)',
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
          children[subtaskIndex] = task;
          group['subtasks'] = children;
          updated[groupIndex] = group;
          await updateTasks(updated);
        }
        for (final controller in controllers.values) {
          controller.dispose();
        }
      }

      Future<void> deleteSubtask(int groupIndex, int subtaskIndex) async {
        final updated = tasks;
        final group = Map<String, dynamic>.from(updated[groupIndex]);
        final children = (group['subtasks'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item as Map)).toList();
        children.removeAt(subtaskIndex);
        group['subtasks'] = children;
        updated[groupIndex] = group;
        await updateTasks(updated);
      }

      Future<void> deleteGroup(int index) async {
        final updated = tasks..removeAt(index);
        await updateTasks(updated);
      }

      Future<void> editTask(int index) async {
        final task = Map<String, dynamic>.from(tasks[index]);
        final controllers = <String, TextEditingController>{
          'name': TextEditingController(text: task['name']?.toString() ?? ''),
          'description': TextEditingController(text: task['description']?.toString() ?? ''),
          'quantity': TextEditingController(text: task['quantity']?.toString() ?? '1'),
          'unitPrice': TextEditingController(text: task['unitPrice']?.toString() ?? '0'),
          'length': TextEditingController(text: task['length']?.toString() ?? ''),
          'width': TextEditingController(text: task['width']?.toString() ?? ''),
          'height': TextEditingController(text: task['height']?.toString() ?? ''),
          'observations': TextEditingController(text: task['observations']?.toString() ?? ''),
        };
        String unit = _effectiveTaskUnit(task);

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
                      _field(controllers['quantity']!, 'Cantidad manual', number: true),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: controllers['unitPrice'],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setDialogState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Precio unitario sin beneficio (€)',
                            border: OutlineInputBorder(), isDense: true,
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Precio unitario con beneficio incluido',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('${_priceWithProfit(controllers['unitPrice']!.text).toStringAsFixed(2)} €/${unit}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Beneficio de empresa: ${widget.profitRate.toStringAsFixed(2)}%',
                              style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await _editMeasurements(
                            task['measurements'] as List? ?? [],
                            task['name']?.toString() ?? 'Subpartida', unit);
                          if (result != null) {
                            task['measurements'] = result;
                            setDialogState(() {});
                          }
                        },
                        icon: const Icon(Icons.straighten),
                        label: Text('Mediciones: ${(task['measurements'] as List? ?? []).length} · ${_measurementLabel(task)}'),
                      ),
                      const SizedBox(height: 8),
                      const Align(alignment: Alignment.centerLeft,
                          child: Text('Dimensiones antiguas (compatibilidad)',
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
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: addFromCatalog,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar y añadir partidas'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: editSpaceMeasurements,
                        icon: const Icon(Icons.straighten),
                        label: const Text('Añadir / editar medidas del espacio'),
                      ),
                    ),
                      Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4, left: 4),
                        child: Text(_measurementSummary(),
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                    ),
                  ],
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
                          if (task['isGroup'] == true) {
                            final children = (task['subtasks'] as List? ?? [])
                                .map((item) => Map<String, dynamic>.from(item as Map))
                                .toList();
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              clipBehavior: Clip.antiAlias,
                              child: ExpansionTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.folder_outlined),
                                ),
                                title: Text(task['name'] ?? 'Partida',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${children.length} subpartidas'),
                                children: [
                                  ...children.asMap().entries.map((entry) {
                                    final subtask = entry.value;
                                    return ListTile(
                                      contentPadding: const EdgeInsets.only(
                                          left: 28, right: 12),
                                      leading: const Icon(Icons.subdirectory_arrow_right),
                                      title: Text(subtask['name'] ?? 'Subpartida'),
                                      subtitle: Text(
                                        '${_taskQuantity(subtask).toStringAsFixed(2)} ${_taskUnit(subtask)}'
                                        ' · ${_priceWithProfit(subtask['unitPrice']).toStringAsFixed(2)} €/${_taskUnit(subtask)}'
                                        '${(subtask['description'] ?? '').toString().isNotEmpty ? '\\n${subtask['description']}' : ''}',
                                      ),
                                      isThreeLine:
                                          (subtask['description'] ?? '').toString().isNotEmpty,
                                      onTap: () => editSubtask(index, entry.key),
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') editSubtask(index, entry.key);
                                          if (value == 'delete') deleteSubtask(index, entry.key);
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                                          PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                                        ],
                                      ),
                                    );
                                  }),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton.icon(
                                        onPressed: () => addSubtask(index),
                                        icon: const Icon(Icons.add),
                                        label: const Text('Añadir subpartida'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          // Compatibilidad con partidas creadas en versiones anteriores.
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
