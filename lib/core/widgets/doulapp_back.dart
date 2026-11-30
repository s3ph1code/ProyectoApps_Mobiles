import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Retrocede en la pila real; si es enlace directo, regresa a su sección.
class DoulappBack extends StatelessWidget {
  final String fallback;
  const DoulappBack({super.key, required this.fallback});
  @override
  Widget build(BuildContext context) => Center(
    child: Material(
      color: const Color(0xDFFFFFFF),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'Atrás',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () {
          final router = GoRouter.maybeOf(context);
          if (router == null) {
            Navigator.maybePop(context);
            return;
          }
          if (router.canPop()) {
            router.pop();
          } else {
            router.go(fallback);
          }
        },
      ),
    ),
  );
}
