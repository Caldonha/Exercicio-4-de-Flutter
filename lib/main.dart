import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lista de Tarefas',
      theme: _buildTheme(),
      home: const TodoPage(),
    );
  }

  ThemeData _buildTheme() {
    final base = ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal));
    final scheme = base.colorScheme;
    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        titleLarge: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700),
        bodyMedium: GoogleFonts.inter(fontSize: 14.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFF7F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: const MaterialStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
          shape: MaterialStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
          side: const MaterialStatePropertyAll(BorderSide.none),
          backgroundColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? scheme.primary.withOpacity(0.12)
                : Colors.transparent,
          ),
          foregroundColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
          textStyle: MaterialStateProperty.resolveWith(
            (states) => TextStyle(
              fontWeight: states.contains(MaterialState.selected) ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
    );
  }
}

class Tarefa {
  final int id;
  String titulo;
  String descricao;
  bool concluida;
  final DateTime dataCriacao;

  Tarefa({
    required this.id,
    required this.titulo,
    required this.descricao,
    this.concluida = false,
    DateTime? dataCriacao,
  }) : dataCriacao = dataCriacao ?? DateTime.now();

  Tarefa copyWith({
    int? id,
    String? titulo,
    String? descricao,
    bool? concluida,
    DateTime? dataCriacao,
  }) {
    return Tarefa(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      concluida: concluida ?? this.concluida,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'concluida': concluida,
      'dataCriacao': dataCriacao.toIso8601String(),
    };
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id'] as int,
      titulo: map['titulo'] as String,
      descricao: map['descricao'] as String,
      concluida: map['concluida'] as bool,
      dataCriacao: DateTime.parse(map['dataCriacao'] as String),
    );
  }
}

class GerenciadorTarefas extends ChangeNotifier {
  static const _storageKey = 'tarefas_storage_v1';
  final List<Tarefa> _tarefas = [];

  List<Tarefa> get tarefas => List.unmodifiable(_tarefas);

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = jsonDecode(jsonStr) as List<dynamic>;
        _tarefas
          ..clear()
          ..addAll(list.map((e) => Tarefa.fromMap(Map<String, dynamic>.from(e))));
      } catch (_) {
        // Ignora erros de parsing e começa vazio
      }
    }
    notifyListeners();
  }

  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_tarefas.map((t) => t.toMap()).toList());
    await prefs.setString(_storageKey, jsonStr);
  }

  void adicionarTarefa(Tarefa tarefa) {
    _tarefas.add(tarefa);
    _salvar();
    notifyListeners();
  }

  void removerTarefa(int id) {
    _tarefas.removeWhere((t) => t.id == id);
    _salvar();
    notifyListeners();
  }

  void marcarConcluida(int id) {
    final t = _tarefas.firstWhere((t) => t.id == id, orElse: () => throw Exception('Tarefa não encontrada'));
    t.concluida = true;
    _salvar();
    notifyListeners();
  }

  void alternarConcluida(int id, bool valor) {
    final t = _tarefas.firstWhere((t) => t.id == id, orElse: () => throw Exception('Tarefa não encontrada'));
    t.concluida = valor;
    _salvar();
    notifyListeners();
  }

  void editarTarefa(int id, {String? titulo, String? descricao}) {
    final t = _tarefas.firstWhere((t) => t.id == id, orElse: () => throw Exception('Tarefa não encontrada'));
    if (titulo != null) t.titulo = titulo;
    if (descricao != null) t.descricao = descricao;
    _salvar();
    notifyListeners();
  }

  List<Tarefa> obterTarefasPorStatus(bool concluida) {
    return _tarefas.where((t) => t.concluida == concluida).toList();
  }
}

enum Filtro { todas, pendentes, concluidas }

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _manager = GerenciadorTarefas();
  Filtro _filtro = Filtro.todas;

  @override
  void initState() {
    super.initState();
    _manager.carregar();
  }

  List<Tarefa> _filtrar(List<Tarefa> tarefas) {
    switch (_filtro) {
      case Filtro.todas:
        return tarefas;
      case Filtro.pendentes:
        return tarefas.where((t) => !t.concluida).toList();
      case Filtro.concluidas:
        return tarefas.where((t) => t.concluida).toList();
    }
  }

  Future<void> _novaTarefaSheet() async {
    final tituloCtrl = TextEditingController();
    final descricaoCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Nova tarefa', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tituloCtrl,
                    decoration: const InputDecoration(labelText: 'Título', prefixIcon: Icon(Icons.title)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o título' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descricaoCtrl,
                    decoration: const InputDecoration(labelText: 'Descrição', prefixIcon: Icon(Icons.notes)),
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_task),
                    label: const Text('Adicionar tarefa'),
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(context, true);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (result == true) {
      final id = DateTime.now().millisecondsSinceEpoch;
      _manager.adicionarTarefa(Tarefa(id: id, titulo: tituloCtrl.text.trim(), descricao: descricaoCtrl.text.trim()));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarefa adicionada')));
    }
  }

  Future<void> _editarTarefaSheet(Tarefa tarefa) async {
    final tituloCtrl = TextEditingController(text: tarefa.titulo);
    final descricaoCtrl = TextEditingController(text: tarefa.descricao);
    final formKey = GlobalKey<FormState>();
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Editar tarefa', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tituloCtrl,
                    decoration: const InputDecoration(labelText: 'Título', prefixIcon: Icon(Icons.title)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o título' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descricaoCtrl,
                    decoration: const InputDecoration(labelText: 'Descrição', prefixIcon: Icon(Icons.notes)),
                    minLines: 2,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Salvar alterações'),
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(context, true);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (result == true) {
      _manager.editarTarefa(
        tarefa.id,
        titulo: tituloCtrl.text.trim(),
        descricao: descricaoCtrl.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarefa atualizada')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novaTarefaSheet,
        icon: const Icon(Icons.add),
        label: const Text('Nova tarefa'),
      ),
      body: AnimatedBuilder(
        animation: _manager,
        builder: (context, _) {
          final todas = _manager.tarefas;
          final lista = _filtrar(todas);
          final pendentes = todas.where((t) => !t.concluida).length;
          final concluidas = todas.where((t) => t.concluida).length;

          return Column(
            children: [
              _Header(scheme: scheme, pendentes: pendentes, concluidas: concluidas, total: todas.length),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: SegmentedButton<Filtro>(
                      segments: const [
                        ButtonSegment(value: Filtro.todas, label: Text('Todas')),
                        ButtonSegment(value: Filtro.pendentes, label: Text('Pendentes')),
                        ButtonSegment(value: Filtro.concluidas, label: Text('Concluídas')),
                      ],
                      selected: { _filtro },
                      onSelectionChanged: (sel) => setState(() => _filtro = sel.first),
                      showSelectedIcon: false,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: lista.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: lista.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final t = lista[index];
                          return _TaskTile(
                            tarefa: t,
                            onToggle: (v) {
                              _manager.alternarConcluida(t.id, v);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v ? 'Tarefa concluída' : 'Tarefa marcada como pendente')));
                            },
                            onEdit: () => _editarTarefaSheet(t),
                            onDelete: () {
                              _manager.removerTarefa(t.id);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarefa excluída')));
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ColorScheme scheme;
  final int pendentes;
  final int concluidas;
  final int total;
  const _Header({required this.scheme, required this.pendentes, required this.concluidas, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF33B5B5), Color(0xFF257B7B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.checklist, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('Lista de Tarefas', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MetricChip(label: 'Total', value: total.toString()),
                  const SizedBox(width: 8),
                  _MetricChip(label: 'Pendentes', value: pendentes.toString()),
                  const SizedBox(width: 8),
                  _MetricChip(label: 'Concluídas', value: concluidas.toString()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  const _MetricChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.black38),
          SizedBox(height: 12),
          Text('Nenhuma tarefa por aqui', style: TextStyle(fontSize: 16, color: Colors.black54)),
          SizedBox(height: 4),
          Text('Crie sua primeira tarefa com o botão abaixo', style: TextStyle(fontSize: 12, color: Colors.black45)),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final Tarefa tarefa;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _TaskTile({required this.tarefa, required this.onToggle, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final completed = tarefa.concluida;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: completed ? const Color(0xFFE8FBF0) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Card(
        child: ListTile(
          leading: Checkbox.adaptive(value: tarefa.concluida, onChanged: (v) => onToggle(v ?? false)),
          title: Text(
            tarefa.titulo,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: tarefa.concluida ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tarefa.descricao.trim().isNotEmpty) Text(tarefa.descricao),
              const SizedBox(height: 4),
              Text('Criada em: ${tarefa.dataCriacao.toLocal().toString().split(".").first}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'edit':
                  onEdit();
                  break;
                case 'delete':
                  onDelete();
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit), title: Text('Editar'))),
              PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete), title: Text('Excluir'))),
            ],
          ),
        ),
      ),
    );
  }
}