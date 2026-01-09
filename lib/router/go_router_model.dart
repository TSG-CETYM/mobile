import 'package:flutter/material.dart';
abstract class RouteModel {
  String titulo;
  String id;
  IconData icono;
  RouteModel({
    required this.id,
    required this.titulo,
    required this.icono,
  });
}
class RouteGroup extends RouteModel {
  final List<RouteModel> views;
  String imagen;
  String ruta;
  RouteGroup({
    super.id = '',
    super.titulo = '',
    this.imagen = '',
    this.ruta = '',
    super.icono = const IconData(0, fontFamily: 'MaterialIcons'),
    List<RouteModel>? views,
  }) : views = views ?? List.of([]);
}
class RouteItem extends RouteModel {
  final String descripcion;
  final String path;
  RouteItem({
    super.id = '',
    super.titulo = '',
    this.path = '',
    this.descripcion = '',
    super.icono = const IconData(0, fontFamily: 'MaterialIcons'),
  });
}
