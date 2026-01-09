import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yerba_mate_app/global/theme.dart';
class RegistroPersonaJuridicaFunc {
  static Row tituloRegistroPersonaJuridicaWeb(BuildContext context,
          {required String descripcion}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              size: 30,
            ),
            onPressed: () => context.pop(context),
          ),
          Flexible(
            child: Text(
              descripcion,
              overflow: TextOverflow.ellipsis,
              style: ThemeCDM.style.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      );
}
