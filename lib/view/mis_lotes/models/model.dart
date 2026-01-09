import 'dart:ui';
class GroupSlice {
  final String label;
  final double value;
  final Color color;
  const GroupSlice(
      {required this.label, required this.value, required this.color});
}
class GroupSummary {
  final String tituloGrupo;
  final double totalKg;
  final int totalTransacciones;
  final List<GroupSlice> slices;
  final String clave;
  final String valor;
  const GroupSummary({
    required this.tituloGrupo,
    required this.totalKg,
    required this.totalTransacciones,
    required this.slices,
    required this.clave,
    required this.valor,
  });
}
