import 'package:material_ui/material_ui.dart';

import '../providers/eta_provider.dart';

class TarjetaEtaWidget extends StatelessWidget {
  const TarjetaEtaWidget({
    super.key,
    required this.etaProvider,
    required this.onActualizar,
  });

  final EtaProvider etaProvider;
  final VoidCallback onActualizar;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: etaProvider,
      builder: (context, _) {
        if (etaProvider.cargando) {
          return Card(
            color: Colors.white,
            elevation: 3,
            shadowColor: const Color(0x1A19324A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE7EBF0)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF315F89)),
              ),
            ),
          );
        }

        if (etaProvider.errorMensaje != null) {
          return Card(
            color: Colors.white,
            elevation: 4,
            shadowColor: const Color(0x1A19324A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFF1D5C9)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Color(0xFFB54708)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      etaProvider.errorMensaje!,
                      style: const TextStyle(
                        color: Color(0xFF49352C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onActualizar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final ruta = etaProvider.rutaEstimada;
        if (ruta == null) {
          return const SizedBox.shrink();
        }

        return Card(
          color: Colors.white,
          elevation: 4,
          shadowColor: const Color(0x1A19324A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE7EBF0)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.route, color: Color(0xFF315F89)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${ruta.distanciaKm.toStringAsFixed(1)} km',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: const Color(0xFF1E2D3D),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.schedule,
                      color: Color(0xFF60758A),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${ruta.duracionMinutos} min',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF1E2D3D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onActualizar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
