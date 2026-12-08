import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AntApp());
}

class AntApp extends StatelessWidget {
  const AntApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ANT · Rastreador de Gastos Hormiga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF141614),
        fontFamily: 'sans-serif',
      ),
      home: const MainShellScreen(),
    );
  }
}

// =============================================================================
// CONTENEDOR PRINCIPAL CON MENÚ INFERIOR CONSTANTE Y ESTADO COMPARTIDO
// =============================================================================
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _indiceTabActual = 0;

  // Controladores Pantalla 1
  final TextEditingController _nombreMetaController = TextEditingController();
  final TextEditingController _montoObjetivoController = TextEditingController();
  final TextEditingController _ahorroInicialController = TextEditingController();

  // Estado global de la meta y alcancía
  bool _metaBloqueada = false;
  int _iconoSeleccionado = 0;
  double _montoObjetivo = 0.0;
  double _ahorroDisponible = 0.0;

  // Estado del último gasto registrado (para Pantalla 3: Realidad)
  bool _hayGastoRegistrado = false;
  double _ultimoMontoGasto = 0.0;
  double _ahorroAntesUltimo = 0.0;
  String _ultimaCategoriaBoton = 'café';
  String _ultimaDescripcion = 'Café helado';
  bool _ultimoFueEsencial = false;

  final _opcionesIcono = [
    {'icono': Icons.smartphone_rounded, 'etiqueta': 'Celular'},
    {'icono': Icons.laptop_mac_rounded, 'etiqueta': 'Laptop'},
    {'icono': Icons.flight_takeoff_rounded, 'etiqueta': 'Viaje'},
    {'icono': Icons.sports_esports_rounded, 'etiqueta': 'Consola'},
    {'icono': Icons.directions_car_filled_rounded, 'etiqueta': 'Auto'},
  ];

  @override
  void dispose() {
    _nombreMetaController.dispose();
    _montoObjetivoController.dispose();
    _ahorroInicialController.dispose();
    super.dispose();
  }

  String get _nombreMetaTexto {
    final texto = _nombreMetaController.text.trim();
    return texto.isEmpty ? 'Operación: Mi meta' : texto;
  }

  String _formatearEntero(double valor) {
    final enteros = valor.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '\$$enteros';
  }

  void _actualizarDesdeInputsIniciales() {
    if (_metaBloqueada) return;
    setState(() {
      _montoObjetivo =
          double.tryParse(_montoObjetivoController.text.replaceAll(',', '')) ??
              0.0;
      _ahorroDisponible =
          double.tryParse(_ahorroInicialController.text.replaceAll(',', '')) ??
              0.0;
    });
  }

  void _accionBotonMetaOAlcancia() {
    if (!_metaBloqueada) {
      final nombre = _nombreMetaController.text.trim();
      final objetivo =
          double.tryParse(_montoObjetivoController.text.replaceAll(',', '')) ??
              0.0;
      final inicial =
          double.tryParse(_ahorroInicialController.text.replaceAll(',', '')) ??
              0.0;

      if (nombre.isEmpty || objetivo <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Escribe el nombre de tu meta y un monto objetivo mayor a \$0.'),
            backgroundColor: Color(0xFF2B2E2B),
          ),
        );
        return;
      }

      setState(() {
        _montoObjetivo = objetivo;
        _ahorroDisponible = inicial;
        _metaBloqueada = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF212421),
          content: Text(
            '¡Meta protegida! Campos bloqueados. Ahora puedes abonar a tu alcancía.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } else {
      _mostrarDialogoAbonarAlcancia();
    }
  }

  void _mostrarDialogoAbonarAlcancia() {
    final TextEditingController abonoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F221F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.savings_outlined, color: Color(0xFF5CE196)),
            SizedBox(width: 8),
            Text(
              'Abonar a mi alcancía',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Cuánto dinero lograste guardar hoy para acercarte a tu meta?',
              style: TextStyle(color: Color(0xFFB5B9B5), fontSize: 13),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF141614),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2E322E)),
              ),
              child: TextField(
                controller: abonoController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
                decoration: const InputDecoration(
                  hintText: 'Ej. 250',
                  hintStyle: TextStyle(color: Color(0xFF5A5E5A), fontSize: 16),
                  border: InputBorder.none,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(left: 14, right: 6, top: 12),
                    child: Text(
                      '\$',
                      style: TextStyle(
                        color: Color(0xFF5CE196),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  prefixIconConstraints:
                      BoxConstraints(minWidth: 0, minHeight: 0),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Color(0xFF8E938E)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final double montoAbono = double.tryParse(
                      abonoController.text.replaceAll(',', '')) ??
                  0.0;
              if (montoAbono > 0) {
                setState(() {
                  _ahorroDisponible += montoAbono;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF212421),
                    content: Text(
                      '¡Sumaste ${_formatearEntero(montoAbono)} a tu alcancía!',
                      style: const TextStyle(color: Color(0xFF5CE196)),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5CE196),
              foregroundColor: const Color(0xFF0E1A12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Sumar ahorro',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _desbloquearParaEditar() {
    setState(() {
      _metaBloqueada = false;
      _ahorroInicialController.text = _ahorroDisponible.toStringAsFixed(2);
    });
  }

  void _onGastoRegistrado({
    required double montoGasto,
    required String categoriaBoton,
    required String descripcionGasto,
    required bool esEsencial,
  }) {
    final double antes = _ahorroDisponible;
    final double despues = esEsencial
        ? _ahorroDisponible
        : (_ahorroDisponible - montoGasto).clamp(0.0, double.infinity);

    setState(() {
      _ahorroAntesUltimo = antes;
      _ahorroDisponible = despues;
      _ultimoMontoGasto = montoGasto;
      _ultimaCategoriaBoton = categoriaBoton;
      _ultimaDescripcion = descripcionGasto;
      _ultimoFueEsencial = esEsencial;
      _hayGastoRegistrado = true;
      _indiceTabActual = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color verdeMenta = Color(0xFF5CE196);
    const Color coralAcento = Color(0xFFFF785A);
    const Color textoGris = Color(0xFF8E938E);

    final Color colorFondoActual = _indiceTabActual == 2
        ? const Color(0xFF171312)
        : const Color(0xFF141614);

    final Color colorAcentoTab = (_indiceTabActual == 2 && !_ultimoFueEsencial)
        ? coralAcento
        : verdeMenta;

    return Scaffold(
      backgroundColor: colorFondoActual,
      body: SafeArea(
        child: IndexedStack(
          index: _indiceTabActual,
          children: [
            // PESTAÑA 0: MI META
            ConfigurarMetaTab(
              nombreMetaController: _nombreMetaController,
              montoObjetivoController: _montoObjetivoController,
              ahorroInicialController: _ahorroInicialController,
              metaBloqueada: _metaBloqueada,
              iconoSeleccionado: _iconoSeleccionado,
              opcionesIcono: _opcionesIcono,
              montoObjetivo: _montoObjetivo,
              ahorroDisponible: _ahorroDisponible,
              onInputChanged: _actualizarDesdeInputsIniciales,
              onIconoChanged: (nuevoIndice) {
                if (!_metaBloqueada) {
                  setState(() => _iconoSeleccionado = nuevoIndice);
                }
              },
              onBotonPrincipalPressed: _accionBotonMetaOAlcancia,
              onIrARegistrarGasto: () => setState(() => _indiceTabActual = 1),
              onDesbloquearMeta: _desbloquearParaEditar,
            ),

            // PESTAÑA 1: REGISTRAR GASTO
            RegistrarGastoTab(
              nombreMeta: _nombreMetaTexto,
              montoObjetivo: _montoObjetivo > 0 ? _montoObjetivo : 5000.0,
              ahorroDisponible: _ahorroDisponible,
              onRegistrarGasto: _onGastoRegistrado,
            ),

            // PESTAÑA 2: REALIDAD
            GolpeRealidadTab(
              hayGastoRegistrado: _hayGastoRegistrado,
              nombreMeta: _nombreMetaTexto,
              montoObjetivo: _montoObjetivo > 0 ? _montoObjetivo : 5000.0,
              ahorroAntes: _ahorroAntesUltimo,
              ahorroDespues: _ahorroDisponible,
              montoGasto: _ultimoMontoGasto,
              categoriaBoton: _ultimaCategoriaBoton,
              descripcionGasto: _ultimaDescripcion,
              esEsencial: _ultimoFueEsencial,
              iconoMeta:
                  _opcionesIcono[_iconoSeleccionado]['icono'] as IconData,
              onVolverARegistrar: () => setState(() => _indiceTabActual = 1),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 10, bottom: 14, left: 16, right: 16),
        decoration: BoxDecoration(
          color: colorFondoActual,
          border: Border(
            top: BorderSide(
              color: _indiceTabActual == 2
                  ? const Color(0xFF282220)
                  : const Color(0xFF232623),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // TAB 0: MI META
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _indiceTabActual = 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.track_changes_rounded,
                      color: _indiceTabActual == 0 ? verdeMenta : textoGris,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mi meta',
                      style: TextStyle(
                        color: _indiceTabActual == 0 ? Colors.white : textoGris,
                        fontSize: 11,
                        fontWeight: _indiceTabActual == 0
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),

              // TAB 1: REGISTRAR GASTO
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _indiceTabActual = 1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 5),
                      decoration: BoxDecoration(
                        color: _indiceTabActual == 1
                            ? verdeMenta.withValues(alpha: 0.18)
                            : colorAcentoTab.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: _indiceTabActual == 1
                            ? verdeMenta
                            : colorAcentoTab,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Registrar gasto',
                      style: TextStyle(
                        color: _indiceTabActual == 1 ? Colors.white : textoGris,
                        fontSize: 11,
                        fontWeight: _indiceTabActual == 1
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),

              // TAB 2: REALIDAD
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _indiceTabActual = 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      color:
                          _indiceTabActual == 2 ? colorAcentoTab : textoGris,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Realidad',
                      style: TextStyle(
                        color: _indiceTabActual == 2 ? Colors.white : textoGris,
                        fontSize: 11,
                        fontWeight: _indiceTabActual == 2
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// PANTALLA 1: CONFIGURAR META Y ALCANCÍA
// =============================================================================
class ConfigurarMetaTab extends StatelessWidget {
  final TextEditingController nombreMetaController;
  final TextEditingController montoObjetivoController;
  final TextEditingController ahorroInicialController;
  final bool metaBloqueada;
  final int iconoSeleccionado;
  final List opcionesIcono;
  final double montoObjetivo;
  final double ahorroDisponible;
  final VoidCallback onInputChanged;
  final ValueChanged<int> onIconoChanged;
  final VoidCallback onBotonPrincipalPressed;
  final VoidCallback onIrARegistrarGasto;
  final VoidCallback onDesbloquearMeta;

  const ConfigurarMetaTab({
    super.key,
    required this.nombreMetaController,
    required this.montoObjetivoController,
    required this.ahorroInicialController,
    required this.metaBloqueada,
    required this.iconoSeleccionado,
    required this.opcionesIcono,
    required this.montoObjetivo,
    required this.ahorroDisponible,
    required this.onInputChanged,
    required this.onIconoChanged,
    required this.onBotonPrincipalPressed,
    required this.onIrARegistrarGasto,
    required this.onDesbloquearMeta,
  });

  double get _progreso {
    if (montoObjetivo <= 0) return 0.0;
    return (ahorroDisponible / montoObjetivo).clamp(0.0, 1.0);
  }

  int get _porcentaje => (_progreso * 100).round();

  double get _faltante =>
      (montoObjetivo - ahorroDisponible).clamp(0.0, double.infinity);

  bool get _tieneNombre => nombreMetaController.text.trim().isNotEmpty;

  String get _tituloTarjetaCrema {
    final texto = nombreMetaController.text.trim();
    if (texto.isEmpty) return 'Tu próxima meta';
    return texto.replaceFirst(
        RegExp(r'^Operación:\s*', caseSensitive: false), '');
  }

  String _formatearMoneda(double valor, {bool conDecimales = true}) {
    final partes = valor.toStringAsFixed(conDecimales ? 2 : 0).split('.');
    final enteros = partes[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return conDecimales ? '\$$enteros.${partes[1]}' : '\$$enteros';
  }

  @override
  Widget build(BuildContext context) {
    const Color tarjetaOscura = Color(0xFF212421);
    const Color bordeSutil = Color(0xFF2E322E);
    const Color verdeMenta = Color(0xFF5CE196);
    const Color cremaClaro = Color(0xFFF3EFE6);
    const Color textoGris = Color(0xFF8E938E);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. BARRA SUPERIOR (LOGO ANT + INDICADOR SI ESTÁ BLOQUEADA)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: verdeMenta.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.bug_report_rounded,
                      color: verdeMenta,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'ANT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              if (metaBloqueada)
                GestureDetector(
                  onTap: onDesbloquearMeta,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: tarjetaOscura,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: bordeSutil),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.lock_outline_rounded,
                            color: verdeMenta, size: 13),
                        SizedBox(width: 5),
                        Text(
                          'META ACTIVA · EDITAR',
                          style: TextStyle(
                            color: textoGris,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),

          // 2. TÍTULO PRINCIPAL Y SUBTÍTULO
          const Text(
            'GASTOS PEQUEÑOS. GRANDES SUEÑOS.',
            style: TextStyle(
              color: verdeMenta,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Dale a tu dinero\nun mejor final.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Elige aquello por lo que vale la pena evitar pequeños antojos.',
            style: TextStyle(
              color: textoGris,
              fontSize: 14,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),

          // 3. CAMPO: NOMBRA TU META
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NOMBRA TU META',
                style: TextStyle(
                  color: textoGris,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
              if (metaBloqueada)
                const Icon(Icons.lock_rounded, color: textoGris, size: 13),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: metaBloqueada ? const Color(0xFF1A1C1A) : tarjetaOscura,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: bordeSutil),
            ),
            child: TextField(
              controller: nombreMetaController,
              enabled: !metaBloqueada,
              onChanged: (_) => onInputChanged(),
              style: TextStyle(
                color: metaBloqueada ? const Color(0xFFB5B9B5) : Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Ej. Operación: Celular nuevo',
                hintStyle: const TextStyle(
                  color: Color(0xFF5A5E5A),
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                suffixIcon: Icon(
                  metaBloqueada ? Icons.lock_outline : Icons.edit_outlined,
                  color: textoGris,
                  size: 19,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. TARJETA CREMA CON MINI MENÚ DESPLEGABLE DE OPCIONES
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cremaClaro,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EL PANORAMA COMPLETO',
                        style: TextStyle(
                          color: Color(0xFF7A766C),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _tituloTarjetaCrema,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _tieneNombre
                              ? const Color(0xFF141614)
                              : const Color(0xFF6E6A60),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        montoObjetivo > 0
                            ? 'Meta de ${_formatearMoneda(montoObjetivo)}'
                            : 'Define cuánto cuesta tu meta',
                        style: const TextStyle(
                          color: Color(0xFF59564E),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // MINI MENÚ DESPLEGABLE DIRECTO
                PopupMenuButton<int>(
                  enabled: !metaBloqueada,
                  initialValue: iconoSeleccionado,
                  onSelected: onIconoChanged,
                  color: const Color(0xFF212421),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFF2E322E)),
                  ),
                  itemBuilder: (context) =>
                      List.generate(opcionesIcono.length, (index) {
                    final opcion = opcionesIcono[index];
                    final bool seleccionada = iconoSeleccionado == index;
                    return PopupMenuItem<int>(
                      value: index,
                      child: Row(
                        children: [
                          Icon(
                            opcion['icono'] as IconData,
                            color: seleccionada ? verdeMenta : Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            opcion['etiqueta'] as String,
                            style: TextStyle(
                              color: seleccionada ? verdeMenta : Colors.white,
                              fontWeight: seleccionada
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                          if (seleccionada) ...[
                            const Spacer(),
                            const Icon(Icons.check_rounded,
                                color: verdeMenta, size: 18),
                          ],
                        ],
                      ),
                    );
                  }),
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E0D2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          opcionesIcono[iconoSeleccionado]['icono'] as IconData,
                          size: 36,
                          color: const Color(0xFF1C1F1C),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              opcionesIcono[iconoSeleccionado]['etiqueta']
                                  as String,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF4A4740),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (!metaBloqueada)
                              const Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 16,
                                color: Color(0xFF4A4740),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 5. CAMPOS NUMÉRICOS (BLOQUEABLES AL CONFIRMAR META)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'MONTO OBJETIVO',
                          style: TextStyle(
                            color: textoGris,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        if (metaBloqueada) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.lock_rounded,
                              color: textoGris, size: 12),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    _CampoMoneda(
                      controller: montoObjetivoController,
                      hintText: 'Ej. 12000',
                      enabled: !metaBloqueada,
                      onChanged: (_) => onInputChanged(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'AHORRO INICIAL',
                          style: TextStyle(
                            color: textoGris,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        if (metaBloqueada) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.lock_rounded,
                              color: textoGris, size: 12),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    _CampoMoneda(
                      controller: ahorroInicialController,
                      hintText: 'Ej. 1500',
                      enabled: !metaBloqueada,
                      onChanged: (_) => onInputChanged(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 6. TARJETA DE PROGRESO DE PRESUPUESTO / ALCANCÍA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: tarjetaOscura,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: bordeSutil),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      metaBloqueada
                          ? 'ALCANCÍA DE META ACTUAL'
                          : 'PRESUPUESTO DISPONIBLE',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Icon(
                      metaBloqueada
                          ? Icons.savings_outlined
                          : Icons.flag_outlined,
                      color: verdeMenta,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatearMoneda(ahorroDisponible, conDecimales: false),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ ${_formatearMoneda(montoObjetivo, conDecimales: false)}',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_porcentaje%',
                      style: const TextStyle(
                        color: verdeMenta,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progreso,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF323632),
                    valueColor: const AlwaysStoppedAnimation<Color>(verdeMenta),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  montoObjetivo <= 0
                      ? 'Ingresa el costo de tu meta y tu ahorro actual arriba.'
                      : _faltante == 0
                          ? '¡Meta alcanzada! Ya tienes el total.'
                          : 'Faltan ${_formatearMoneda(_faltante, conDecimales: false)}. ${metaBloqueada ? "Sigue abonando a tu alcancía." : "Ya estás en el juego."}',
                  style: const TextStyle(
                    color: textoGris,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 7. BOTÓN VERDE PRINCIPAL (PROTEGER META -> ABONAR A ALCANCÍA)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onBotonPrincipalPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: verdeMenta,
                foregroundColor: const Color(0xFF0E1A12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      metaBloqueada
                          ? 'Abonar ahorro a mi alcancía'
                          : 'Le entro. Proteger mi meta.',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    metaBloqueada
                        ? Icons.savings_rounded
                        : Icons.arrow_forward_rounded,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 8. BOTÓN EXTRA PARA IR A REGISTRAR UN GASTO
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onIrARegistrarGasto,
              style: OutlinedButton.styleFrom(
                foregroundColor: verdeMenta,
                side: const BorderSide(color: bordeSutil, width: 1.2),
                backgroundColor: tarjetaOscura,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
              label: const Text(
                'Ir a registrar un gasto',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Un rastreador de hábitos, no un banco. No se mueve dinero real.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF686C68),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampoMoneda extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool enabled;
  final ValueChanged<String> onChanged;

  const _CampoMoneda({
    required this.controller,
    required this.hintText,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? const Color(0xFF212421) : const Color(0xFF1A1C1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2E322E)),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        style: TextStyle(
          color: enabled ? Colors.white : const Color(0xFFB5B9B5),
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF5A5E5A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 14, right: 6, top: 13),
            child: Text(
              '\$',
              style: TextStyle(
                color: Color(0xFF8E938E),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}

// =============================================================================
// PANTALLA 2: REGISTRAR UN GASTO PEQUEÑO (SIN PÍLDORA SUPERIOR)
// =============================================================================
class RegistrarGastoTab extends StatefulWidget {
  final String nombreMeta;
  final double montoObjetivo;
  final double ahorroDisponible;
  final void Function({
    required double montoGasto,
    required String categoriaBoton,
    required String descripcionGasto,
    required bool esEsencial,
  }) onRegistrarGasto;

  const RegistrarGastoTab({
    super.key,
    required this.nombreMeta,
    required this.montoObjetivo,
    required this.ahorroDisponible,
    required this.onRegistrarGasto,
  });

  @override
  State<RegistrarGastoTab> createState() => _RegistrarGastoTabState();
}

class _RegistrarGastoTabState extends State<RegistrarGastoTab> {
  final TextEditingController _montoGastoController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  int _categoriaSeleccionada = 0;
  bool _esNecesidad = false;

  final _categorias = [
    {
      'nombre': 'Café',
      'boton': 'café',
      'defaultDesc': 'Café helado',
      'hint': 'Ej. Café helado, latte, capuchino...',
      'icono': Icons.coffee_outlined,
    },
    {
      'nombre': 'Antojos',
      'boton': 'antojo',
      'defaultDesc': 'Antojo rápido',
      'hint': 'Ej. Papas, galletas, refresco...',
      'icono': Icons.lunch_dining_outlined,
    },
    {
      'nombre': 'Transporte',
      'boton': 'viaje',
      'defaultDesc': 'Viaje corto',
      'hint': 'Ej. Viaje corto en app, taxi...',
      'icono': Icons.directions_car_outlined,
    },
  ];

  @override
  void dispose() {
    _montoGastoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  double get _montoActual =>
      double.tryParse(_montoGastoController.text.replaceAll(',', '')) ?? 0.0;

  String _formatearEntero(double valor) {
    final enteros = valor.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '\$$enteros';
  }

  void _borrarUltimoDigito() {
    final texto = _montoGastoController.text;
    if (texto.isNotEmpty) {
      setState(() {
        _montoGastoController.text = texto.substring(0, texto.length - 1);
      });
    }
  }

  void _procesarGasto() {
    if (_montoActual <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe arriba cuánto gastaste (ej. 30) para verlo.'),
          backgroundColor: Color(0xFF2B2E2B),
        ),
      );
      return;
    }

    final double monto = _montoActual;
    final cat = _categorias[_categoriaSeleccionada];
    final String descripcion = _descripcionController.text.trim().isEmpty
        ? (cat['defaultDesc'] as String)
        : _descripcionController.text.trim();

    setState(() {
      _montoGastoController.clear();
      _descripcionController.clear();
    });

    widget.onRegistrarGasto(
      montoGasto: monto,
      categoriaBoton: cat['boton'] as String,
      descripcionGasto: descripcion,
      esEsencial: _esNecesidad,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color tarjetaOscura = Color(0xFF212421);
    const Color bordeSutil = Color(0xFF2E322E);
    const Color verdeMenta = Color(0xFF5CE196);
    const Color textoGris = Color(0xFF8E938E);

    final String etiquetaBotonCategoria =
        _categorias[_categoriaSeleccionada]['boton'] as String;
    final String hintDescripcion =
        _categorias[_categoriaSeleccionada]['hint'] as String;
    final String montoBoton = _montoActual % 1 == 0
        ? _montoActual.toStringAsFixed(0)
        : _montoActual.toStringAsFixed(2);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. BARRA SUPERIOR (SOLO LOGO ANT)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: verdeMenta.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bug_report_rounded,
                  color: verdeMenta,
                  size: 22,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'ANT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 2. TÍTULO PRINCIPAL
          const Text(
            'Gasto pequeño.\nRegístralo en grande.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 33,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lo pequeño cuenta. De eso se trata.',
            style: TextStyle(
              color: textoGris,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          // 3. TARJETA DE MONTO GRANDE
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: tarjetaOscura,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: bordeSutil),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '¿CUÁNTO FUE?',
                      style: TextStyle(
                        color: textoGris,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      'MXN',
                      style: TextStyle(
                        color: textoGris,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      '\$',
                      style: TextStyle(
                        color: textoGris,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _montoGastoController,
                        onChanged: (_) => setState(() {}),
                        cursorColor: verdeMenta,
                        cursorWidth: 2.5,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}')),
                        ],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.0,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: Color(0xFF4C504C),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _borrarUltimoDigito,
                      icon: const Icon(
                        Icons.backspace_outlined,
                        color: textoGris,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. CATEGORÍAS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CATEGORÍA',
                style: TextStyle(
                  color: textoGris,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _categoriaSeleccionada =
                        (_categoriaSeleccionada + 1) % _categorias.length;
                  });
                },
                child: const Text(
                  'Cambiar ↗',
                  style: TextStyle(
                    color: verdeMenta,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_categorias.length, (index) {
              final bool activa = _categoriaSeleccionada == index;
              final item = _categorias[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      right: index < _categorias.length - 1 ? 10 : 0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _categoriaSeleccionada = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: activa
                            ? verdeMenta.withValues(alpha: 0.14)
                            : tarjetaOscura,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: activa ? verdeMenta : bordeSutil,
                          width: activa ? 1.5 : 1.0,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            item['icono'] as IconData,
                            color: activa ? verdeMenta : textoGris,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['nombre'] as String,
                            style: TextStyle(
                              color: activa ? verdeMenta : textoGris,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          // 5. CAMPO: ¿QUÉ FUE?
          const Text(
            '¿QUÉ FUE?',
            style: TextStyle(
              color: textoGris,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: tarjetaOscura,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: bordeSutil),
            ),
            child: TextField(
              controller: _descripcionController,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: hintDescripcion,
                hintStyle: const TextStyle(
                  color: Color(0xFF5A5E5A),
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                suffixIcon: const Icon(
                  Icons.edit_outlined,
                  color: textoGris,
                  size: 19,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 6. SELECTOR: ¿ERA UNA NECESIDAD?
          const Text(
            'SÉ HONESTO. ¿ERA UNA NECESIDAD?',
            style: TextStyle(
              color: textoGris,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: tarjetaOscura,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: bordeSutil),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _esNecesidad = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: !_esNecesidad
                            ? const Color(0xFF2B2F2B)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: !_esNecesidad
                              ? const Color(0xFF454A45)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.circle,
                            color: Color(0xFFE06C53),
                            size: 8,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'No esencial',
                            style: TextStyle(
                              color: !_esNecesidad ? Colors.white : textoGris,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _esNecesidad = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _esNecesidad
                            ? const Color(0xFF2B2F2B)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _esNecesidad
                              ? const Color(0xFF454A45)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: _esNecesidad ? verdeMenta : textoGris,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Esencial',
                            style: TextStyle(
                              color: _esNecesidad ? Colors.white : textoGris,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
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
          const SizedBox(height: 8),
          const Text(
            'Las necesidades no son el enemigo. Lo esencial no da culpa.',
            style: TextStyle(
              color: textoGris,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 22),

          // 7. RESUMEN DE META + BOTÓN VERDE DE REGISTRO
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.nombreMeta,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textoGris,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_formatearEntero(widget.ahorroDisponible)} / ${_formatearEntero(widget.montoObjetivo)} disponibles',
                style: const TextStyle(
                  color: verdeMenta,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _procesarGasto,
              style: ElevatedButton.styleFrom(
                backgroundColor: verdeMenta,
                foregroundColor: const Color(0xFF0E1A12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      _montoActual > 0
                          ? 'Registrar \$$montoBoton $etiquetaBotonCategoria'
                          : 'Registrar $etiquetaBotonCategoria',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.add_rounded, size: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PANTALLA 3: GOLPE DE REALIDAD (SIN PÍLDORA SUPERIOR)
// =============================================================================
class GolpeRealidadTab extends StatelessWidget {
  final bool hayGastoRegistrado;
  final String nombreMeta;
  final double montoObjetivo;
  final double ahorroAntes;
  final double ahorroDespues;
  final double montoGasto;
  final String categoriaBoton;
  final String descripcionGasto;
  final bool esEsencial;
  final IconData iconoMeta;
  final VoidCallback onVolverARegistrar;

  const GolpeRealidadTab({
    super.key,
    required this.hayGastoRegistrado,
    required this.nombreMeta,
    required this.montoObjetivo,
    required this.ahorroAntes,
    required this.ahorroDespues,
    required this.montoGasto,
    required this.categoriaBoton,
    required this.descripcionGasto,
    required this.esEsencial,
    required this.iconoMeta,
    required this.onVolverARegistrar,
  });

  String _formatearEntero(double valor) {
    final enteros = valor.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '\$$enteros';
  }

  String get _nombreMetaLimpio =>
      nombreMeta.replaceFirst(RegExp(r'^Operación:\s*', caseSensitive: false), '');

  String get _fraseHormiga {
    if (!hayGastoRegistrado) {
      return '“Aún no registras gastos hoy. Tu $_nombreMetaLimpio sigue intacto.”';
    }
    final String montoTxt = montoGasto % 1 == 0
        ? '\$${montoGasto.toStringAsFixed(0)}'
        : '\$${montoGasto.toStringAsFixed(2)}';

    if (esEsencial) {
      return '“$montoTxt bien usados. Tu $_nombreMetaLimpio sigue a salvo.”';
    }
    if (categoriaBoton == 'café') {
      return '“Tu $_nombreMetaLimpio llamó. Sigue esperando.”';
    }
    if (categoriaBoton == 'antojo') {
      return '“Ese antojo duró 5 minutos. Tu $_nombreMetaLimpio espera.”';
    }
    return '“$montoTxt menos para tu $_nombreMetaLimpio. Piénsalo bien.”';
  }

  @override
  Widget build(BuildContext context) {
    const Color tarjetaOscura = Color(0xFF221E1C);
    const Color bordeSutil = Color(0xFF332B28);
    const Color coralAcento = Color(0xFFFF785A);
    const Color verdeMenta = Color(0xFF5CE196);
    const Color textoGris = Color(0xFF9C928E);

    final Color colorTema =
        (!hayGastoRegistrado || esEsencial) ? verdeMenta : coralAcento;

    final double antesReal = hayGastoRegistrado ? ahorroAntes : ahorroDespues;
    final double progresoAntes =
        montoObjetivo > 0 ? (antesReal / montoObjetivo).clamp(0.0, 1.0) : 0.0;
    final double progresoDespues = montoObjetivo > 0
        ? (ahorroDespues / montoObjetivo).clamp(0.0, 1.0)
        : 0.0;

    final int pctAntes = (progresoAntes * 100).round();
    final int pctDespues = (progresoDespues * 100).round();
    final int diferenciaPct = (pctAntes - pctDespues).clamp(0, 100);

    final double faltanteDespues =
        (montoObjetivo - ahorroDespues).clamp(0.0, double.infinity);

    final String montoTexto = montoGasto % 1 == 0
        ? montoGasto.toStringAsFixed(0)
        : montoGasto.toStringAsFixed(2);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. BARRA SUPERIOR (SOLO LOGO ANT)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorTema.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bug_report_rounded,
                  color: colorTema,
                  size: 22,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'ANT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 2. ETIQUETA SUPERIOR + TÍTULO DE IMPACTO
          Text(
            !hayGastoRegistrado
                ? 'ESTADO DE TU META / AL DÍA'
                : '${descripcionGasto.toUpperCase()} / ${esEsencial ? 'ESENCIAL' : 'NO ESENCIAL'}',
            style: TextStyle(
              color: colorTema,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            !hayGastoRegistrado
                ? 'Tu meta está\nprotegida.'
                : esEsencial
                    ? 'Necesidad cubierta.\nSin remordimientos.'
                    : 'Un sorbo pasa.\nLos retrocesos también.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 33,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),

          // 3. TARJETA DE RESPUESTA OFICIAL DE ANT (SOLO TEXTO)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorTema,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RESPUESTA OFICIAL DE ANT',
                  style: TextStyle(
                    color: Color(0xFF141815),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _fraseHormiga,
                  style: const TextStyle(
                    color: Color(0xFF141815),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141815),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (!hayGastoRegistrado || esEsencial)
                              ? Icons.shield_outlined
                              : Icons.trending_down_rounded,
                          color: colorTema,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          (!hayGastoRegistrado || esEsencial)
                              ? '\$0'
                              : '-\$$montoTexto',
                          style: TextStyle(
                            color: colorTema,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 4. TARJETA DE IMPACTO EN EL PRESUPUESTO DE LA META
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: tarjetaOscura,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: bordeSutil),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D2826),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        iconoMeta,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombreMeta,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'PRESUPUESTO DE META DISPONIBLE',
                            style: TextStyle(
                              color: textoGris,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hayGastoRegistrado
                          ? 'Antes del $categoriaBoton'
                          : 'Presupuesto inicial',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${_formatearEntero(antesReal)} / ${_formatearEntero(montoObjetivo)} · $pctAntes%',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF302A27), height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatearEntero(ahorroDespues),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ ${_formatearEntero(montoObjetivo)}',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$pctDespues%',
                      style: const TextStyle(
                        color: verdeMenta,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progresoAntes,
                        minHeight: 8,
                        backgroundColor: const Color(0xFF332D2A),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            coralAcento.withValues(alpha: 0.65)),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progresoDespues,
                        minHeight: 8,
                        backgroundColor: Colors.transparent,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(verdeMenta),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hayGastoRegistrado
                          ? 'Después del $categoriaBoton · Faltan ${_formatearEntero(faltanteDespues)}'
                          : 'Faltan ${_formatearEntero(faltanteDespues)} para lograrlo',
                      style: const TextStyle(
                        color: textoGris,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      (!hayGastoRegistrado || esEsencial)
                          ? 'Sin penalización'
                          : diferenciaPct > 0
                              ? '-$diferenciaPct punto${diferenciaPct == 1 ? '' : 's'} %'
                              : '-\$$montoTexto al avance',
                      style: TextStyle(
                        color: colorTema,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. NOTA INFORMATIVA
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: textoGris,
                size: 16,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Impacto ilustrativo en tu meta, no una transferencia. Tu ahorro real sigue intacto. Lo esencial no recibe penalización.',
                  style: TextStyle(
                    color: textoGris,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 6. BOTÓN VERDE INFERIOR
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onVolverARegistrar,
              style: ElevatedButton.styleFrom(
                backgroundColor: verdeMenta,
                foregroundColor: const Color(0xFF0E1A12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      hayGastoRegistrado
                          ? '¿Los próximos \$$montoTexto? De vuelta a la meta.'
                          : 'Registrar un gasto pequeño',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, size: 22),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              hayGastoRegistrado
                  ? 'Un $categoriaBoton no define tu historia. Tu próxima decisión sí.'
                  : 'Cada peso que evitas gastar hoy te acerca a tu objetivo.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textoGris,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}