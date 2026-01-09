import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/bloc/info_ui_app/info_ui_app_bloc.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/view/formulario_dinamico/model/enums.dart';
import 'package:flutter_crud_esquemas_dynamicos_mobile/widgets/custom_button.dart';
import 'package:flutter_models_provider/global/environment.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/config_app/config_app_bloc.dart';

class DialogoNotificacionApp extends StatefulWidget {
  const DialogoNotificacionApp({super.key});
  @override
  State<DialogoNotificacionApp> createState() => _DialogoNotificacionAppState();
}

class _DialogoNotificacionAppState extends State<DialogoNotificacionApp>
    with TickerProviderStateMixin {
  static const _green = Color(0xFF0AA56B);
  static const _grayText = Color(0xFF4F4F4F);
  late PageController _pageController;
  int _currentPage = 0;
  bool isHover = false;
  Timer? _autoPlayTimer;
  Timer? _progressTimer;
  bool _isUserInteracting = false;
  bool _isPaused = false;
  double _progressValue = 0.0;
  static const Duration _autoPlayDuration = Duration(seconds: 3);
  static const Duration _animationDuration = Duration(milliseconds: 800);
  static const Duration _progressUpdateInterval = Duration(milliseconds: 50);
  List<String> _currentImages = [];
  List<String> buscarImagenesNotificacion(ConfigAppState state) {
    final Map<String, dynamic> dataNotificacion = {
      ...state.dataNotificacion[EnvironmentApiRest.data],
    };
    final Map<String, dynamic> imagenes = dataNotificacion['imagen'] ?? {};
    return imagenes.values
        .map((imagen) => imagen?.toString() ?? '')
        .where((img) => img.isNotEmpty)
        .toList();
  }

  String buscarTitulo(ConfigAppState state) {
    final Map<String, dynamic> dataNotificacion = {
      ...state.dataNotificacion[EnvironmentApiRest.data],
    };
    return dataNotificacion['titulo'] ?? '';
  }

  bool isMostrarDescripcion(ConfigAppState state) {
    final Map<String, dynamic> dataNotificacion = {
      ...state.dataNotificacion[EnvironmentApiRest.data],
    };
    return dataNotificacion['visualizaDescripcion'] ?? false;
  }

  String buscarDescripcion(ConfigAppState state) {
    final Map<String, dynamic> dataNotificacion = {
      ...state.dataNotificacion[EnvironmentApiRest.data],
    };
    return dataNotificacion['descripcion'] ?? '';
  }

  String buscarLink(ConfigAppState state) {
    final Map<String, dynamic> dataNotificacion = {
      ...state.dataNotificacion[EnvironmentApiRest.data],
    };
    final String link = dataNotificacion['link'] ?? '';
    return link;
  }

  Future<void> _abrirLink(String url) async {
    if (url.isEmpty) return;
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Manejar error al abrir el enlace
    }
  }

  void _mostrarImagenExpandida(
    BuildContext context,
    List<String> imagenes,
    int indiceInicial,
    bool isWeb,
  ) {
    if (!isWeb) return;
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (BuildContext context) {
        return _ImagenExpandidaDialog(
          imagenes: imagenes,
          indiceInicial: indiceInicial,
        );
      },
    );
  }

  void _startAutoPlay() {
    _stopAutoPlay();
    if (!_isPaused && _currentImages.length > 1 && mounted) {
      _resetProgress();
      _startProgressAnimation();
      _autoPlayTimer = Timer.periodic(_autoPlayDuration, (timer) {
        if (!_isUserInteracting && mounted && !_isPaused) {
          _pageController.animateToPage(
            _currentPage + 1,
            duration: _animationDuration,
            curve: Curves.easeInOutCubic,
          );
        }
      });
    }
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _startProgressAnimation() {
    _progressTimer?.cancel();
    setState(() {
      _progressValue = 0.0;
    });
    _progressTimer = Timer.periodic(_progressUpdateInterval, (timer) {
      if (mounted && !_isPaused && !_isUserInteracting) {
        setState(() {
          _progressValue +=
              _progressUpdateInterval.inMilliseconds /
              _autoPlayDuration.inMilliseconds;
          if (_progressValue >= 1.0) {
            _progressValue = 1.0;
          }
        });
      }
    });
  }

  void _resetProgress() {
    if (mounted) {
      setState(() {
        _progressValue = 0.0;
      });
    }
  }

  void _onUserInteractionStart() {
    setState(() {
      _isUserInteracting = true;
    });
    _stopAutoPlay();
    _progressTimer?.cancel();
  }

  void _onUserInteractionEnd() {
    setState(() {
      _isUserInteracting = false;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (!_isUserInteracting && mounted && !_isPaused) {
        _startAutoPlay();
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    if (_isPaused) {
      _stopAutoPlay();
    } else {
      _startAutoPlay();
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1000);
    _currentPage = 1000;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final state = context.read<ConfigAppBloc>().state;
        _currentImages = buscarImagenesNotificacion(state);
        if (_currentImages.length > 1) {
          _startAutoPlay();
        }
      }
    });
  }

  @override
  void dispose() {
    _stopAutoPlay();
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildImageCarouselExpanded(List<String> imagenes, bool isWeb) {
    _currentImages = imagenes;
    if (imagenes.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported_outlined, size: 48, color: _green),
              SizedBox(height: 8),
              Text(
                'Imagen no disponible',
                style: TextStyle(color: _grayText, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }
    Widget buildImageWidget(int index) {
      return Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MouseRegion(
                onEnter: (event) {
                  setState(() {
                    isHover = true;
                  });
                },
                onExit: (event) {
                  setState(() {
                    isHover = false;
                  });
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      imagenes[index],
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return Center(
                          child: CircularProgressIndicator(
                            color: _green,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: _green,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Error al cargar imagen',
                                style: TextStyle(
                                  color: _grayText,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (isWeb)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Opacity(
                          opacity: isHover ? 1.0 : 0.0,
                          child: InkWell(
                            onTap: () => _mostrarImagenExpandida(
                              context,
                              imagenes,
                              index,
                              isWeb,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.fullscreen,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (imagenes.length == 1) {
      return buildImageWidget(0);
    }
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onPanStart: (_) => _onUserInteractionStart(),
            onPanEnd: (_) => _onUserInteractionEnd(),
            onTapDown: (_) => _onUserInteractionStart(),
            onTapUp: (_) => _onUserInteractionEnd(),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                    _resetProgress();
                    if (!_isUserInteracting && !_isPaused && mounted) {
                      _startProgressAnimation();
                    }
                  },
                  itemCount: null,
                  itemBuilder: (context, index) {
                    final realIndex = index % imagenes.length;
                    return buildImageWidget(realIndex);
                  },
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Material(
                    color: Theme.of(
                      context,
                    ).colorScheme.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _togglePlayPause,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          _isPaused ? Icons.play_arrow : Icons.pause,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            imagenes.length,
            (index) => _buildProgressIndicator(
              index,
              index == (_currentPage % imagenes.length),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildProgressIndicator(int index, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
      ),
      child: isActive && !_isPaused && !_isUserInteracting
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: Theme.of(context).colorScheme.primary,
                ),
                height: 8,
                width: double.infinity,
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constrains) {
        return BlocBuilder<InfoUiAppBloc, InfoUiAppState>(
          builder: (context, stateUI) {
            final bool isWeb = stateUI.screenType == ScreenType.expanded;
            final double dialogWidth = isWeb
                ? (constrains.maxWidth > 1200 ? 600 : 500)
                : constrains.maxWidth * 0.92;
            final double maxDialogWidth =
                constrains.maxWidth - (isWeb ? 48 : 32);
            final double finalDialogWidth = dialogWidth > maxDialogWidth
                ? maxDialogWidth
                : dialogWidth;
            return BlocBuilder<ConfigAppBloc, ConfigAppState>(
              builder: (context, state) {
                final List<String> imagenes = buscarImagenesNotificacion(state);
                final String titulo = buscarTitulo(state);
                final bool mostrarDescripcion = isMostrarDescripcion(state);
                final String descripcion = buscarDescripcion(state);
                final String link = buscarLink(state);
                return Dialog(
                  insetPadding: EdgeInsets.fromLTRB(
                    isWeb ? 24 : 16,
                    isWeb ? 24 : 16,
                    isWeb ? 24 : 16,
                    isWeb ? 24 : 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    width: finalDialogWidth,
                    height: isWeb
                        ? constrains.maxHeight * 0.65
                        : constrains.maxHeight * 0.95,
                    constraints: BoxConstraints(
                      maxWidth: finalDialogWidth,
                      maxHeight: isWeb
                          ? constrains.maxHeight * 0.85
                          : constrains.maxHeight,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            if (titulo.isNotEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.fromLTRB(
                                  isWeb ? 24 : 20,
                                  isWeb ? 20 : 16,
                                  isWeb ? 50 : 45,
                                  isWeb ? 16 : 12,
                                ),
                                child: TextWidget.titleSmall(
                                  texto: titulo,
                                  maxlineas: 2,
                                  textAling: TextAlign.center,
                                ),
                              ),
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: isWeb ? 20 : 16,
                                      ),
                                      child: _buildImageCarouselExpanded(
                                        imagenes,
                                        isWeb,
                                      ),
                                    ),
                                  ),
                                  if (mostrarDescripcion &&
                                          descripcion.isNotEmpty ||
                                      link.isNotEmpty)
                                    Container(
                                      constraints: BoxConstraints(
                                        maxHeight: isWeb ? 120 : 100,
                                      ),
                                      child: SingleChildScrollView(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: isWeb ? 20 : 16,
                                          vertical: 8,
                                        ),
                                        child: Column(
                                          children: [
                                            if (mostrarDescripcion &&
                                                descripcion.isNotEmpty)
                                              Container(
                                                width: double.infinity,
                                                margin: EdgeInsets.only(
                                                  bottom: isWeb ? 12 : 8,
                                                ),
                                                padding: EdgeInsets.all(
                                                  isWeb ? 16 : 12,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .surfaceContainerLow,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .outline
                                                        .withValues(alpha: 0.2),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: TextWidget.textSmall(
                                                  texto: descripcion,
                                                  textAling: TextAlign.justify,
                                                  maxlineas: 3,
                                                ),
                                              ),
                                            if (link.isNotEmpty)
                                              SizedBox(
                                                width: double.infinity,
                                                child: InkWell(
                                                  onTap: () => _abrirLink(link),
                                                  child: Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: isWeb
                                                              ? 8
                                                              : 6,
                                                          horizontal: isWeb
                                                              ? 4
                                                              : 2,
                                                        ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.link,
                                                          color: Colors.blue,
                                                          size: isWeb ? 16 : 14,
                                                        ),
                                                        SizedBox(
                                                          width: isWeb ? 6 : 4,
                                                        ),
                                                        Flexible(
                                                          child: Text(
                                                            link,
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.blue,
                                                              fontSize: isWeb
                                                                  ? 14
                                                                  : 13,
                                                              decoration:
                                                                  TextDecoration
                                                                      .underline,
                                                              decorationColor:
                                                                  Colors.blue,
                                                            ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (!isWeb)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.fromLTRB(
                                  isWeb ? 24 : 16,
                                  0,
                                  isWeb ? 24 : 16,
                                  isWeb ? 16 : 8,
                                ),
                                child: SizedBox(
                                  height: isWeb ? 48 : 44,
                                  child: CustomButton(
                                    textoBoton: 'Cerrar',
                                    onPressed: () {
                                      context.read<ConfigAppBloc>().add(
                                        DialogoEnVisualizacion(
                                          mostrarDialogo: false,
                                        ),
                                      );
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (isWeb)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              onPressed: () {
                                context.read<ConfigAppBloc>().add(
                                  DialogoEnVisualizacion(mostrarDialogo: false),
                                );
                                Navigator.of(context).pop();
                              },
                              icon: Icon(
                                Icons.close,
                                color: _grayText,
                                size: isWeb ? 24 : 20,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ImagenExpandidaDialog extends StatefulWidget {
  final List<String> imagenes;
  final int indiceInicial;
  const _ImagenExpandidaDialog({
    required this.imagenes,
    required this.indiceInicial,
  });
  @override
  State<_ImagenExpandidaDialog> createState() => _ImagenExpandidaDialogState();
}

class _ImagenExpandidaDialogState extends State<_ImagenExpandidaDialog> {
  late int indiceActual;
  static const _green = Color(0xFF0AA56B);
  static const _grayText = Color(0xFF4F4F4F);
  @override
  void initState() {
    super.initState();
    indiceActual = widget.indiceInicial;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          InteractiveViewer(
            minScale: 0.1,
            maxScale: 5.0,
            constrained: false,
            key: ValueKey(indiceActual),
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.imagenes[indiceActual],
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: _green,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: _green,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Error al cargar imagen',
                                style: TextStyle(
                                  color: _grayText,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (widget.imagenes.length > 1)
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: indiceActual > 0
                        ? () {
                            setState(() {
                              indiceActual--;
                            });
                          }
                        : null,
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: indiceActual > 0 ? Colors.white : Colors.grey,
                      size: 24,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ),
          if (widget.imagenes.length > 1)
            Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: indiceActual < widget.imagenes.length - 1
                        ? () {
                            setState(() {
                              indiceActual++;
                            });
                          }
                        : null,
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      color: indiceActual < widget.imagenes.length - 1
                          ? Colors.white
                          : Colors.grey,
                      size: 24,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 24),
                padding: const EdgeInsets.all(8),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.imagenes.length > 1)
                    Text(
                      '${indiceActual + 1} de ${widget.imagenes.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  const Text(
                    'Usa la rueda del mouse para hacer zoom',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
