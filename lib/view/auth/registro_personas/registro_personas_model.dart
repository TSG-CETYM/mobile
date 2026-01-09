part of 'registro_personas.dart';
class _CardRegistroPersona extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final String descripcion;
  final Function() onChanged;
  final Color? backgroundColor;
  final bool desactivarCampo;
  final bool isWorking;
  const _CardRegistroPersona(
      {required this.titulo,
      required this.icono,
      required this.descripcion,
      required this.onChanged,
      this.backgroundColor = Colors.white,
      required this.desactivarCampo,
      required this.isWorking});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      elevation: 3,
      child: Column(
        children: [
          _CabeceraCard(
            titulo: titulo,
            icono: icono,
          ),
          _DescripcionTarjeta(
            descripcion: descripcion,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0, left: 30, right: 30),
            child: CustomButton(
              isWorking: isWorking,
              textoBoton: 'Registrar',
              desactivarCampo: desactivarCampo,
              onPressed: onChanged,
            ),
          )
        ],
      ),
    );
  }
}
class _DescripcionTarjeta extends StatelessWidget {
  const _DescripcionTarjeta({
    required this.descripcion,
  });
  final String descripcion;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: TextWidget.textMedium(
        textAling: TextAlign.center,
        texto: descripcion,
        maxlineas: 4,
      ),
    );
  }
}
class _CabeceraCard extends StatelessWidget {
  const _CabeceraCard({
    required this.titulo,
    required this.icono,
  });
  final String titulo;
  final IconData icono;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _decorationTituloCard(),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              icono,
              size: 40,
              color: Colors.black,
            ),
          ),
          Flexible(
            child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Colors.black12,
                      width: 1,
                    ),
                  ),
                ),
                padding: EdgeInsets.all(10),
                child: TextWidget.titleMedium(
                  texto: titulo,
                  tipoFuente: FontWeight.bold,
                )),
          ),
        ],
      ),
    );
  }
  BoxDecoration _decorationTituloCard() {
    return BoxDecoration(
        border: Border(
      bottom: BorderSide(
        color: Colors.black12,
        width: 1,
      ),
    ));
  }
}
