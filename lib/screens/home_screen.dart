import 'package:flutter/material.dart';
import 'doctores_screen.dart';
import 'pacientes_screen.dart';
import 'citas_screen.dart';
import 'reportes_screen.dart';
import 'historial_screen.dart';
import 'usuarios_screen.dart';
import 'especialidades_screen.dart';
import '../services/login_service.dart';
import '../services/api_service.dart';
import '../services/drawer_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Map<String, dynamic>? _resumen;
  bool _loadingResumen = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
    _loadResumen();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              LoginService.logout();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE57373),
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadResumen() async {
    setState(() => _loadingResumen = true);
    try {
      if (LoginService.isDoctor) {
        final idDoc = LoginService.currentUser?.idDoctor;
        List citas = [];
        int totalPacientes = 0;
        if (idDoc != null) {
          citas = await ApiService.getCitasDeDoctor(idDoc);
          final pacientes = await ApiService.getPacientesPorDoctor(idDoc);
          totalPacientes = pacientes.length;
        }
        int atendidas = 0;
        int pendientes = 0;
        int canceladas = 0;
        int reprogramadas = 0;
        for (final c in citas) {
          final s = (c.estado ?? '').toLowerCase();
          if (s == 'atendida') {
            atendidas++;
          } else if (s == 'pendiente') {
            pendientes++;
          } else if (s == 'cancelada') {
            canceladas++;
          } else if (s == 'reprogramada') {
            reprogramadas++;
          }
        }
        setState(() {
          _resumen = {
            'total_pacientes': totalPacientes.toString(),
            'total_citas': citas.length.toString(),
            'citas_por_estado': [
              {'estado': 'pendiente', 'cantidad': pendientes.toString()},
              {'estado': 'atendida', 'cantidad': atendidas.toString()},
              {'estado': 'cancelada', 'cantidad': canceladas.toString()},
              {'estado': 'reprogramada', 'cantidad': reprogramadas.toString()},
            ],
          };
          _loadingResumen = false;
        });
      } else {
        final r = await ApiService.getResumenGeneral();
        setState(() {
          _resumen = r['success'] == true ? r['data'] : null;
          _loadingResumen = false;
        });
      }
    } catch (_) {
      setState(() => _loadingResumen = false);
    }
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
            // Header minimalista
            _buildHeader(context, isWideScreen),

            // Contenido principal
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadResumen,
                color: const Color(0xFF00BCD4),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWideScreen ? 1400 : double.infinity,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWideScreen ? 48 : (isMediumScreen ? 32 : 20),
                          vertical: isWideScreen ? 32 : 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Saludo personalizado
                            _buildGreeting(isWideScreen),
                            SizedBox(height: isWideScreen ? 40 : 24),

                            if (_loadingResumen)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(60),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (_resumen == null)
                              _buildErrorCard()
                            else ...[
                              // Estadísticas principales
                              _buildStatsSection(isWideScreen, isMediumScreen),
                              SizedBox(height: isWideScreen ? 40 : 32),

                              // Accesos rápidos
                              _buildQuickAccessSection(isWideScreen, isMediumScreen),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
          // Botón de menú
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

          // Logo y título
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
                Icons.local_hospital_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'MediCitas',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
              letterSpacing: -0.5,
            ),
          ),

          const Spacer(),

          // Botón de cerrar sesión
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _showLogoutDialog,
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFE57373)),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(),
              tooltip: 'Cerrar sesión',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting(bool isWide) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.1),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOut,
        )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¡Hola, ${LoginService.currentUser?.usuario ?? 'Usuario'}! 👋',
              style: TextStyle(
                fontSize: isWide ? 32 : 26,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bienvenido de vuelta al sistema de gestión de citas médicas',
              style: TextStyle(
                fontSize: isWide ? 16 : 15,
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(bool isWide, bool isMedium) {
    final crossAxisCount = isWide ? 4 : (isMedium ? 2 : 2);
    final childAspectRatio = isWide ? 1.4 : (isMedium ? 1.3 : 1.1);

    final List<_StatCardData> stats = [
      if (!LoginService.isDoctor)
        _StatCardData(
          title: 'Doctores',
          value: (_resumen!['total_doctores'] ?? '0').toString(),
          icon: Icons.medical_services_rounded,
          gradient: const [Color(0xFF667EEA), Color(0xFF764BA2)],
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const DoctoresScreen())),
        ),
      _StatCardData(
        title: 'Pacientes',
        value: (_resumen!['total_pacientes'] ?? '0').toString(),
        icon: Icons.people_rounded,
        gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const PacientesScreen())),
      ),
      _StatCardData(
        title: 'Total Citas',
        value: (_resumen!['total_citas'] ?? '0').toString(),
        icon: Icons.calendar_month_rounded,
        gradient: const [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const CitasScreen())),
      ),
      _StatCardData(
        title: 'Pendientes',
        value: (() {
          final l = _resumen!['citas_por_estado'] as List?;
          final m = l?.firstWhere(
            (e) => (e['estado']?.toString().toLowerCase() ?? '') == 'pendiente',
            orElse: () => {'cantidad': '0'},
          );
          return (m?['cantidad'] ?? '0').toString();
        })(),
        icon: Icons.access_time_rounded,
        gradient: const [Color(0xFFFFA726), Color(0xFFFB8C00)],
        onTap: LoginService.isDoctor
            ? () {}
            : () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ReportesScreen())),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estadísticas',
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
            childAspectRatio: childAspectRatio,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            return _buildAnimatedStatCard(stats[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildAnimatedStatCard(_StatCardData data, int index) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.1,
            0.6 + (index * 0.1),
            curve: Curves.easeOut,
          ),
        )),
        child: _ModernStatCard(data: data),
      ),
    );
  }

  Widget _buildQuickAccessSection(bool isWide, bool isMedium) {
    final List<_QuickAccessData> actions = [
      if (!LoginService.isDoctor)
        _QuickAccessData(
          title: 'Doctores',
          subtitle: 'Gestionar médicos',
          icon: Icons.medical_services_rounded,
          color: const Color(0xFF667EEA),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const DoctoresScreen())),
        ),
      if (LoginService.isAdmin)
        _QuickAccessData(
          title: 'Especialidades',
          subtitle: 'Gestionar especialidades',
          icon: Icons.category_rounded,
          color: const Color(0xFFFF6B6B),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const EspecialidadesScreen())),
        ),
      _QuickAccessData(
        title: 'Pacientes',
        subtitle: 'Ver pacientes',
        icon: Icons.people_rounded,
        color: const Color(0xFF11998E),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const PacientesScreen())),
      ),
      _QuickAccessData(
        title: 'Citas',
        subtitle: 'Agendar y gestionar',
        icon: Icons.calendar_today_rounded,
        color: const Color(0xFFFF6B6B),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const CitasScreen())),
      ),
      if (!LoginService.isDoctor)
        _QuickAccessData(
          title: 'Reportes',
          subtitle: 'Estadísticas y análisis',
          icon: Icons.assessment_rounded,
          color: const Color(0xFFFFA726),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ReportesScreen())),
        ),
      _QuickAccessData(
        title: 'Historial',
        subtitle: 'Ver historial médico',
        icon: Icons.history_rounded,
        color: const Color(0xFF9C27B0),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const HistorialScreen())),
      ),
      if (LoginService.isAdmin)
        _QuickAccessData(
          title: 'Usuarios',
          subtitle: 'Gestionar usuarios',
          icon: Icons.manage_accounts_rounded,
          color: const Color(0xFF00BCD4),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const UsuariosScreen())),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Accesos Rápidos',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        if (isWide || isMedium)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 3 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isWide ? 2.5 : 2.2,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              return _buildAnimatedQuickAccess(actions[index], index);
            },
          )
        else
          Column(
            children: actions.map((action) {
              return _buildAnimatedQuickAccess(
                  action, actions.indexOf(action));
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildAnimatedQuickAccess(_QuickAccessData data, int index) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            0.3 + (index * 0.05),
            0.7 + (index * 0.05),
            curve: Curves.easeOut,
          ),
        )),
        child: _QuickAccessCard(data: data),
      ),
    );
  }

  Widget _buildErrorCard() {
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
              Icons.error_outline_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'No se pudo cargar el resumen',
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
}

// Data classes
class _StatCardData {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  _StatCardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
}

class _QuickAccessData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _QuickAccessData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

// Stat Card Widget
class _ModernStatCard extends StatefulWidget {
  final _StatCardData data;

  const _ModernStatCard({required this.data});

  @override
  State<_ModernStatCard> createState() => _ModernStatCardState();
}

class _ModernStatCardState extends State<_ModernStatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.data.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.data.gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.data.gradient.first
                    .withOpacity(_isHovered ? 0.4 : 0.25),
                blurRadius: _isHovered ? 25 : 20,
                offset: Offset(0, _isHovered ? 12 : 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.data.onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        widget.data.icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.data.value,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.data.title,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Quick Access Card Widget
class _QuickAccessCard extends StatefulWidget {
  final _QuickAccessData data;

  const _QuickAccessCard({required this.data});

  @override
  State<_QuickAccessCard> createState() => _QuickAccessCardState();
}

class _QuickAccessCardState extends State<_QuickAccessCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.data.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isHovered ? 0.08 : 0.04),
                blurRadius: _isHovered ? 20 : 15,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.data.onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: widget.data.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        widget.data.icon,
                        color: widget.data.color,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.data.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.data.subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: const Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
