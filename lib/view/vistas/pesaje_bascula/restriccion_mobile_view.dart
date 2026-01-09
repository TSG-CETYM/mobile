import 'package:flutter/material.dart';
import 'package:yerba_mate_app/router/go_router.dart';
class PesajeBasculaRestrictionScreen extends StatefulWidget {
  const PesajeBasculaRestrictionScreen({super.key});
  @override
  State<PesajeBasculaRestrictionScreen> createState() =>
      _PesajeBasculaRestrictionScreenState();
}
class _PesajeBasculaRestrictionScreenState
    extends State<PesajeBasculaRestrictionScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _rippleController;
  late AnimationController _slideUpController;
  late AnimationController _cardStaggerController;
  late Animation<double> _breathingAnimation;
  late Animation<double> _rippleAnimation;
  late Animation<Offset> _slideUpAnimation;
  late Animation<double> _fadeAnimation;
  final List<Animation<double>> _cardAnimations = [];
  final List<Animation<Offset>> _cardSlideAnimations = [];
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }
  void _initializeAnimations() {
    _breathingController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _breathingAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));
    _rippleController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _rippleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));
    _slideUpController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideUpAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideUpController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideUpController,
      curve: Curves.easeOut,
    ));
    _cardStaggerController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    for (int i = 0; i < 3; i++) {
      final startInterval = 0.1 * i;
      final endInterval = 0.4 + (0.2 * i);
      _cardAnimations.add(
        Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: _cardStaggerController,
          curve: Interval(
            startInterval,
            endInterval,
            curve: Curves.easeOutCubic,
          ),
        )),
      );
      _cardSlideAnimations.add(
        Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _cardStaggerController,
          curve: Interval(
            startInterval,
            endInterval,
            curve: Curves.easeOutCubic,
          ),
        )),
      );
    }
    _slideUpController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _cardStaggerController.forward();
    });
  }
  @override
  void dispose() {
    _breathingController.dispose();
    _rippleController.dispose();
    _slideUpController.dispose();
    _cardStaggerController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SlideTransition(
            position: _slideUpAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 480),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 32,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    _buildContent(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: const Center(
        child: Text(
          'Pesaje Báscula',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
  Widget _buildContent() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        children: [
          _buildAnimatedIcon(),
          const SizedBox(height: 32),
          _buildMessage(),
          const SizedBox(height: 32),
          _buildInfoCards(),
          const SizedBox(height: 32),
          _buildActionButton(),
        ],
      ),
    );
  }
  Widget _buildAnimatedIcon() {
    return SizedBox(
      height: 120,
      width: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _rippleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _rippleAnimation.value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFE0B2).withValues(
                      alpha: 1.0 - _rippleController.value,
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _breathingAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _breathingAnimation.value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFFE0B2),
                  ),
                  child: const Icon(
                    Icons.hourglass_empty,
                    size: 60,
                    color: Color(0xFFF57C00),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  Widget _buildMessage() {
    return Column(
      children: [
        const Text(
          'Funcionalidad no disponible',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C1B1F),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'El módulo de Pesaje Báscula requiere una pantalla más amplia para su correcto funcionamiento.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF49454F),
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Esta función está optimizada para ordenadores.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF49454F),
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  Widget _buildInfoCards() {
    final cardData = [
      {
        'icon': Icons.info,
        'title': '¿Por qué esta restricción?',
        'description':
            'Las tablas de datos y controles requieren espacio horizontal para visualizarse correctamente.',
      },
      {
        'icon': Icons.desktop_windows,
        'title': 'Dispositivos recomendados',
        'description':
            'Usa un ordenador o dispositivo con pantalla horizontal para acceder a todas las funciones.',
      },
    ];
    return Column(
      children: List.generate(
        cardData.length,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: FadeTransition(
            opacity: _cardAnimations[index],
            child: SlideTransition(
              position: _cardSlideAnimations[index],
              child: _InfoCard(
                icon: cardData[index]['icon'] as IconData,
                title: cardData[index]['title'] as String,
                description: cardData[index]['description'] as String,
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => context.customGo(Gorouter.inicio),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Volver al menú principal',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
class _InfoCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.description,
  });
  @override
  State<_InfoCard> createState() => _InfoCardState();
}
class _InfoCardState extends State<_InfoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _hoverAnimation;
  bool _isHovered = false;
  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _hoverAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeInOut,
    ));
  }
  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: AnimatedBuilder(
        animation: _hoverAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -2 * _hoverAnimation.value),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isHovered
                      ? const Color(0xFF1B5E20)
                      : const Color(0xFFCAC4D0),
                  width: 1,
                ),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    widget.icon,
                    size: 24,
                    color: const Color(0xFF1B5E20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1C1B1F),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF49454F),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
