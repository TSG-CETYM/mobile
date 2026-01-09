part of 'filtros_view.dart';
extension on _DateRangeFilterState {
  void _controllersInitialization() {
    _fechaDesdeController = TextEditingController();
    _fechaHastaController = TextEditingController();
  }
  void _controllersDisposes() {
    _fechaDesdeController.dispose();
    _fechaHastaController.dispose();
  }
  Row _buildTitle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.filter_list,
          size: 20,
          color: Colors.red[400],
        ),
        const SizedBox(width: 8),
        Text(
          'Filtros',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }
  Widget _buildStatusChip() {
    final tieneFiltroFechas = _fechaDesdeController.text.isNotEmpty ||
        _fechaHastaController.text.isNotEmpty;
    final tieneFiltros = tieneFiltroFechas;
    if (!tieneFiltros) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[200]!,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'Sin filtros',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600]!,
          ),
        ),
      );
    }
    return Row(
      children: [
        if (tieneFiltroFechas) _buildDateChip(),
        if (tieneFiltros) ...[
          const SizedBox(width: 5),
          InkWellWidget(
            padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
            onTap: () => _clearFilters(),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.close,
                size: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ],
    );
  }
  Widget _buildDateChip() {
    String chipText;
    if (_fechaDesdeController.text.isNotEmpty &&
        _fechaHastaController.text.isNotEmpty) {
      chipText =
          '${_fechaDesdeController.text} - ${_fechaHastaController.text}';
    } else if (_fechaDesdeController.text.isNotEmpty) {
      chipText = 'Desde: ${_fechaDesdeController.text}';
    } else {
      chipText = 'Hasta: ${_fechaHastaController.text}';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ThemeCDM.colorAzulCeTYM.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ThemeCDM.colorAzulCeTYM,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.date_range_outlined,
            size: 12,
            color: ThemeCDM.colorAzulCeTYM,
          ),
          const SizedBox(width: 4),
          Text(
            chipText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ThemeCDM.colorAzulCeTYM,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDateField({
    required TextEditingController controller,
    required String titulo,
    required Function(String) onSubmitted,
  }) {
    return TextfieldWidget.fecha(
      labelTitulo: titulo,
      tituloNegrita: true,
      onSubmitted: onSubmitted,
      controller: controller,
    );
  }
}
