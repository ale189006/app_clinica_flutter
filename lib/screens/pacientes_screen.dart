import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/paciente.dart';
import '../services/login_service.dart';
import 'historial_screen.dart';
import '../services/drawer_menu.dart';
import 'detalle_paciente_screen.dart';

class PacientesScreen extends StatefulWidget {
  const PacientesScreen({Key? key}) : super(key: key);

  @override
  State<PacientesScreen> createState() => _PacientesScreenState();
}

class _PacientesScreenState extends State<PacientesScreen>
    with SingleTickerProviderStateMixin {
  List<Paciente> pacientes = [];
  List<Paciente> filteredPacientes = [];
  bool isLoading = true;
  String searchText = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    loadPacientes();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadPacientes() async {
    setState(() => isLoading = true);
    try {
      List<Paciente> data;
      if (LoginService.isDoctor) {
        final idDoc = LoginService.currentUser?.idDoctor;
        if (idDoc == null) {
          data = [];
        } else {
          data = await ApiService.getPacientesPorDoctor(idDoc);
        }
      } else {
        data = await ApiService.getPacientes();
      }
      setState(() {
        pacientes = data;
        filteredPacientes = data;
        isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() => isLoading = false);
      _showMessage('Error al cargar pacientes', isError: true);
    }
  }

  void _applyFilters() {
    List<Paciente> filtered = List.from(pacientes);

    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      filtered = filtered.where((p) {
        final nombre = '${p.nombres} ${p.apellidos}'.toLowerCase();
        final dni = p.dni.toLowerCase();
        return nombre.contains(query) || dni.contains(query);
      }).toList();
    }

    setState(() => filteredPacientes = filtered);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFE57373) : const Color(0xFF66BB6A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showFormDialog({Paciente? paciente}) {
    final nombresController = TextEditingController(
      text: paciente?.nombres ?? '',
    );
    final apellidosController = TextEditingController(
      text: paciente?.apellidos ?? '',
    );
    final dniController = TextEditingController(text: paciente?.dni ?? '');
    final edadController = TextEditingController(
      text: paciente?.edad?.toString() ?? '',
    );
    final telefonoController = TextEditingController(
      text: paciente?.telefono ?? '',
    );
    final direccionController = TextEditingController(
      text: paciente?.direccion ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF11998E).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                paciente == null ? Icons.add_rounded : Icons.edit_rounded,
                color: const Color(0xFF11998E),
              ),
            ),
            const SizedBox(width: 12),
            Text(paciente == null ? 'Nuevo Paciente' : 'Editar Paciente'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombresController,
                decoration: const InputDecoration(
                  labelText: 'Nombres *',
                  prefixIcon: Icon(Icons.person_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: apellidosController,
                decoration: const InputDecoration(
                  labelText: 'Apellidos *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dniController,
                decoration: const InputDecoration(
                  labelText: 'DNI *',
                  prefixIcon: Icon(Icons.badge_rounded),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: edadController,
                decoration: const InputDecoration(
                  labelText: 'Edad',
                  prefixIcon: Icon(Icons.cake_rounded),
                  helperText: 'Opcional',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  prefixIcon: Icon(Icons.phone_rounded),
                  helperText: 'Opcional',
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: direccionController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  prefixIcon: Icon(Icons.home_rounded),
                  helperText: 'Opcional',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombresController.text.isEmpty ||
                  apellidosController.text.isEmpty ||
                  dniController.text.isEmpty) {
                _showMessage('Complete los campos obligatorios', isError: true);
                return;
              }

              final newPaciente = Paciente(
                idPaciente: paciente?.idPaciente,
                dni: dniController.text,
                nombres: nombresController.text,
                apellidos: apellidosController.text,
                edad: int.tryParse(edadController.text),
                telefono: telefonoController.text,
                direccion: direccionController.text,
              );

              final result = paciente == null
                  ? await ApiService.insertPaciente(newPaciente)
                  : await ApiService.updatePaciente(newPaciente);

              Navigator.pop(context);

              if (result['success']) {
                _showMessage(result['message']);
                loadPacientes();
              } else {
                _showMessage(result['message'], isError: true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF11998E),
            ),
            child: Text(paciente == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _deletePaciente(Paciente paciente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE57373).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  const Icon(Icons.warning_rounded, color: Color(0xFFE57373)),
            ),
            const SizedBox(width: 12),
            const Text('Confirmar eliminación'),
          ],
        ),
        content: Text(
            '¿Desea eliminar a ${paciente.nombres} ${paciente.apellidos}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE57373)),
            onPressed: () async {
              Navigator.pop(context);
              final result =
                  await ApiService.deletePaciente(paciente.idPaciente!);
              _showMessage(result['message'],
                  isError: result['success'] != true);
              if (result['success']) loadPacientes();
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWideScreen = size.width > 900;
    final isMediumScreen = size.width > 600 && size.width <= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: const DrawerMenu(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isWideScreen),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildContent(isWideScreen, isMediumScreen),
            ),
          ],
        ),
      ),
      floatingActionButton: LoginService.isDoctor
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showFormDialog(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo Paciente'),
              backgroundColor: const Color(0xFF11998E),
            ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 20,
        vertical: isWide ? 24 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: Color(0xFF334155)),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF11998E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.people_rounded,
              color: Color(0xFF11998E),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Pacientes',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF11998E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_rounded,
                    size: 18, color: Color(0xFF11998E)),
                const SizedBox(width: 6),
                Text(
                  '${filteredPacientes.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF11998E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide, bool isMedium) {
    return RefreshIndicator(
      onRefresh: loadPacientes,
      color: const Color(0xFF11998E),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: isWide ? 1400 : double.infinity),
            child: Padding(
              padding: EdgeInsets.all(isWide ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchBar(isWide, isMedium),
                  const SizedBox(height: 24),
                  if (pacientes.isEmpty)
                    _buildEmptyState()
                  else if (filteredPacientes.isEmpty)
                    _buildNoResultsState()
                  else
                    _buildPacientesList(isWide, isMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isWide, bool isMedium) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11998E).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF11998E),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Buscar Paciente',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                if (searchText.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        searchText = '';
                        _applyFilters();
                      });
                    },
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    label: const Text('Limpiar'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o DNI',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                filled: true,
                fillColor: const Color(0xFFF5F7FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (v) {
                setState(() {
                  searchText = v.trim();
                  _applyFilters();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPacientesList(bool isWide, bool isMedium) {
    final crossAxisCount = isWide ? 3 : (isMedium ? 2 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lista de Pacientes',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isWide ? 1.1 : (isMedium ? 1.0 : 1.4),
          ),
          itemCount: filteredPacientes.length,
          itemBuilder: (context, index) {
            return _buildPacienteCard(filteredPacientes[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildPacienteCard(Paciente paciente, int index) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.05,
            0.5 + (index * 0.05),
            curve: Curves.easeOut,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetallePacienteScreen(paciente: paciente),
                ),
              );
              if (result == true) loadPacientes();
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF11998E).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.history_rounded,
                            color: Color(0xFF11998E)),
                        tooltip: 'Ver historial',
                        onPressed: () {
                          if (paciente.idPaciente == null) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HistorialScreen(
                                  idPaciente: paciente.idPaciente!),
                            ),
                          );
                        },
                      ),
                      if (!LoginService.isDoctor)
                        PopupMenuButton(
                          icon: const Icon(Icons.more_vert_rounded,
                              color: Color(0xFF94A3B8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_rounded,
                                      size: 20, color: Color(0xFFE57373)),
                                  SizedBox(width: 8),
                                  Text('Eliminar',
                                      style:
                                          TextStyle(color: Color(0xFFE57373))),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showFormDialog(paciente: paciente);
                            } else if (value == 'delete') {
                              _deletePaciente(paciente);
                            }
                          },
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '${paciente.nombres} ${paciente.apellidos}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF11998E).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'DNI: ${paciente.dni}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF11998E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (paciente.edad != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.cake_rounded,
                            size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          '${paciente.edad} años',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (paciente.telefono != null &&
                      paciente.telefono!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.phone_rounded,
                            size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            paciente.telefono!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F7FA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_outline_rounded,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            LoginService.isDoctor
                ? 'Aún no tienes pacientes asignados'
                : 'No hay pacientes registrados',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            LoginService.isDoctor
                ? 'Los pacientes aparecerán aquí cuando sean asignados'
                : 'Comienza agregando tu primer paciente',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(40),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No se encontraron pacientes',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}