import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:view_ui_flutter/widgets/widgets.dart';
import 'package:yerba_mate_app/bloc/registro/registro_bloc.dart';
import 'package:yerba_mate_app/global/theme.dart';
class PdfPreviewWidget extends StatelessWidget {
  final String fileName;
  const PdfPreviewWidget({
    super.key,
    required this.fileName,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: ThemeCDM.colorFondoMarron,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: 300,
            height: 250,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: Container(
                    width: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color:
                          ThemeCDM.colorVerdeOscuroCeTYM.withValues(alpha: 0.3),
                    ),
                    child: Icon(Icons.picture_as_pdf_rounded,
                        size: 110, color: Colors.grey[200]),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  fileName,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          Positioned(
            top: -20,
            right: -20,
            child: InkWellWidget(
              onTap: () =>
                  context.read<RegistroBloc>().add(OnEliminarAdjunto()),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
