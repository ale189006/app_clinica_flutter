import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/login_service.dart';
import '../models/usuario.dart';
import '../services/drawer_menu.dart';
import 'home_screen.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen>
    with SingleTickerProviderStateMixin {
  List<Usuario> usuarios = [];
  List<Usuario> filteredUsuarios = [];
  bool isLoading = true;
  late AnimationController _animationController;
  String searchText = '';
  String? filtroRol;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
    loadUsuarios();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadUsuarios() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getUsuarios();
      if (!mounted) return;
      setState(() {
        usuarios = data;
        filteredUsuarios = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showMessage('Error al cargar usuarios', isError: true);
    }
  }

  void _applyFilters() {
    List<Usuario> base = List.from(usuarios);

    if (filtroRol != null) {
      base = base.where((u) => u.rol.toLowerCase() == filtroRol).toList();
    }

    if (searchText.isNotEmpty) {
      final query = searchText.toLowerCase();
      base = base.where((u) {
        return u.usuario.toLowerCase().contains(query);
      }).toList();
    }

    setState(() => filteredUsuarios = base);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFE57373) : const Color(0xFF00BCD4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showFormDialog([Usuario? u]) {
    final usuarioCtrl = TextEditingController(text: u?.usuario ?? '');
    final correoCtrl = TextEditingController(text: u?.correo ?? '');
    final passwordCtrl = TextEditingController();
    const rolItems = ['admin', 'doctor', 'recepcionista'];
    String selectedRol = u?.rol.toLowerCase() ?? 'recepcionista';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                u == null ? Icons.person_add_rounded : Icons.edit_rounded,
                color: const Color(0xFF00BCD4),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(u == null ? 'Nuevo Usuario' : 'Editar Usuario'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: usuarioCtrl,
                decoration: InputDecoration(
                  labelText: 'Usuario',
                  prefixIcon: const Icon(Icons.person_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: correoCtrl,
                decoration: InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: const Icon(Icons.email_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordCtrl,
                decoration: InputDecoration(
                  labelText: u == null ? 'Contraseña' : 'Nueva contraseña (opcional)',
                  prefixIcon: const Icon(Icons.lock_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedRol,
                items: rolItems
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Row(
                            children: [
                              Icon(
                                _getRolIcon(r),
                                size: 20,
                                color: _getRolColor(r),
                              ),
                              const SizedBox(width: 12),
                              Text(r[0].toUpperCase() + r.substring(1)),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => selectedRol = v ?? selectedRol,
                decoration: InputDecoration(
                  labelText: 'Rol',
                  prefixIcon: const Icon(Icons.badge_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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
          ElevatedButton(
            onPressed: () async {
              if (usuarioCtrl.text.isEmpty ||
                  correoCtrl.text.isEmpty ||
                  (u == null && passwordCtrl.text.isEmpty)) {
                _showMessage('Complete los campos obligatorios', isError: true);
                return;
              }
              final body = {
                if (u != null) 'id_usuario': u.idUsuario.toString(),
                'usuario': usuarioCtrl.text,
                'correo': correoCtrl.text,
                'password': passwordCtrl.text,
                'rol': selectedRol,
              };
              final res = u == null
                  ? await ApiService.insertUsuario(body)
                  : await ApiService.updateUsuario(body);
              if (!mounted) return;
              Navigator.pop(context);
              _showMessage(
                res['message']?.toString() ??
                    (res['success'] == true ? 'Usuario guardado' : 'Error'),
                isError: res['success'] != true,
              );
              if (res['success'] == true) loadUsuarios();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BCD4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(u == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Usuario u) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Color(0xFFE57373),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Confirmar eliminación'),
          ],
        ),
        content: Text('¿Estás seguro de eliminar al usuario "${u.usuario}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final res = await ApiService.deleteUsuario(u.idUsuario);
              _showMessage(
                res['message']?.toString() ?? 'Usuario eliminado',
                isError: res['success'] != true,
              );
              if (res['success'] == true) loadUsuarios();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE57373),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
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
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00BCD4),
                      ),
                    )
                  : usuarios.isEmpty
                      ? _buildEmptyState()
                      : _buildContent(isWideScreen, isMediumScreen),
            ),
          ],
        ),
      ),
      floatingActionButton: LoginService.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showFormDialog(),
              backgroundColor: const Color(0xFF00BCD4),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text(
                'Nuevo Usuario',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              elevation: 4,
            )
          : null,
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
          InkWell(
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00BCD4), Color(0xFF26C6DA)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.manage_accounts_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Gestión de Usuarios',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide, bool isMedium) {
    return RefreshIndicator(
      onRefresh: loadUsuarios,
      color: const Color(0xFF00BCD4),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 1400 : double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : (isMedium ? 32 : 20),
                vertical: isWide ? 32 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStats(isWide, isMedium),
                  const SizedBox(height: 24),
                  _buildFilters(isWide, isMedium),
                  const SizedBox(height: 24),
                  _buildUsersList(isWide, isMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStats(bool isWide, bool isMedium) {
    final totalAdmins = usuarios.where((u) => u.rol.toLowerCase() == 'admin').length;
    final totalDoctors = usuarios.where((u) => u.rol.toLowerCase() == 'doctor').length;
    final totalRecep = usuarios.where((u) => u.rol.toLowerCase() == 'recepcionista').length;

    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00BCD4), Color(0xFF26C6DA)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00BCD4).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                'Total',
                usuarios.length.toString(),
                Icons.people_rounded,
              ),
            ),
            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
            Expanded(
              child: _buildStatItem(
                'Admins',
                totalAdmins.toString(),
                Icons.admin_panel_settings_rounded,
              ),
            ),
            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
            Expanded(
              child: _buildStatItem(
                'Doctores',
                totalDoctors.toString(),
                Icons.medical_services_rounded,
              ),
            ),
            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
            Expanded(
              child: _buildStatItem(
                'Recep.',
                totalRecep.toString(),
                Icons.assignment_ind_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(bool isWide, bool isMedium) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  onChanged: (v) {
                    searchText = v.trim();
                    _applyFilters();
                  },
                  decoration: const InputDecoration(
                    hintText: 'Buscar usuario...',
                    prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF64748B)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: DropdownButtonFormField<String?>(
                  value: filtroRol,
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Todos los roles')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'doctor', child: Text('Doctor')),
                    DropdownMenuItem(value: 'recepcionista', child: Text('Recepcionista')),
                  ],
                  onChanged: (v) {
                    setState(() {
                      filtroRol = v;
                      _applyFilters();
                    });
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.filter_list_rounded, size: 20, color: Color(0xFF64748B)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  dropdownColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList(bool isWide, bool isMedium) {
    if (filteredUsuarios.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              const Text(
                'No se encontraron usuarios',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Usuarios',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF00BCD4).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${filteredUsuarios.length}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00BCD4),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filteredUsuarios.asMap().entries.map((entry) {
          return _buildAnimatedUserCard(entry.value, entry.key);
        }).toList(),
      ],
    );
  }

  Widget _buildAnimatedUserCard(Usuario usuario, int index) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              index * 0.05,
              0.4 + (index * 0.05),
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: _UserCard(
          usuario: usuario,
          onEdit: LoginService.isAdmin ? () => _showFormDialog(usuario) : null,
          onDelete: LoginService.isAdmin ? () => _confirmDelete(usuario) : null,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFE3F2FD),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_rounded,
                size: 80,
                color: const Color(0xFF00BCD4).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No hay usuarios registrados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Comienza agregando tu primer usuario',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getRolIcon(String rol) {
    switch (rol.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'doctor':
        return Icons.medical_services_rounded;
      case 'recepcionista':
        return Icons.assignment_ind_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  Color _getRolColor(String rol) {
    switch (rol.toLowerCase()) {
      case 'admin':
        return const Color(0xFFE57373);
      case 'doctor':
        return const Color(0xFF667EEA);
      case 'recepcionista':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFF94A3B8);
    }
  }
}

class _UserCard extends StatelessWidget {
  final Usuario usuario;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _UserCard({
    required this.usuario,
    this.onEdit,
    this.onDelete,
  });

  Color _getRolColor() {
    switch (usuario.rol.toLowerCase()) {
      case 'admin':
        return const Color(0xFFE57373);
      case 'doctor':
        return const Color(0xFF667EEA);
      case 'recepcionista':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  IconData _getRolIcon() {
    switch (usuario.rol.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'doctor':
        return Icons.medical_services_rounded;
      case 'recepcionista':
        return Icons.assignment_ind_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rolColor = _getRolColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: rolColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _getRolIcon(),
                color: rolColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    usuario.usuario,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: rolColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      usuario.rol,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: rolColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit' && onEdit != null) onEdit!();
                  if (v == 'delete' && onDelete != null) onDelete!();
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                itemBuilder: (context) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_rounded, size: 20, color: Color(0xFF00BCD4)),
                          SizedBox(width: 12),
                          Text('Editar'),
                        ],
                      ),
                    ),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_rounded, size: 20, color: Color(0xFFE57373)),
                          SizedBox(width: 12),
                          Text('Eliminar'),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.more_vert_rounded,
                    color: Color(0xFF94A3B8),
                    size: 20,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
