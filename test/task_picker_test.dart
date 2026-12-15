import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller_mobile/core/api/api_client.dart';
import 'package:taller_mobile/features/alerts/order_sections.dart';

/// Catálogo fijo, sin red.
class _ApiFalsa extends ApiClient {
  @override
  Future<List<dynamic>> getTaskCatalog() async => [
        {'id': 'c1', 'description': 'Medir compresión del cilindro 1', 'category': 'Motor', 'active': true, 'source': 'MANUAL'},
        {'id': 'c2', 'description': 'Revisar bujías', 'category': 'Encendido', 'active': true, 'source': 'IA'},
        {'id': 'c3', 'description': 'Medir voltaje de batería', 'category': 'Eléctrico', 'active': true, 'source': 'MANUAL'},
      ];
}

void main() {
  TareaElegida? elegida;

  Future<void> abrir(WidgetTester tester, {List<dynamic> enLaOrden = const []}) async {
    elegida = null;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              elegida = await elegirTarea(context, _ApiFalsa(), enLaOrden: enLaOrden);
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('lista el catálogo sin las tareas que la orden ya tiene', (tester) async {
    await abrir(tester, enLaOrden: [
      {'id': 't1', 'taskId': 'c2'},
    ]);
    expect(find.text('Medir compresión del cilindro 1'), findsOneWidget);
    expect(find.text('Medir voltaje de batería'), findsOneWidget);
    expect(find.text('Revisar bujías'), findsNothing);
  });

  testWidgets('elegir una tarea devuelve su id del catálogo', (tester) async {
    await abrir(tester);
    await tester.enterText(find.byKey(const ValueKey('buscar-tarea')), 'compresion');
    await tester.pumpAndSettle();
    expect(find.text('Medir voltaje de batería'), findsNothing);
    await tester.tap(find.text('Medir compresión del cilindro 1'));
    await tester.pumpAndSettle();
    expect(elegida?.taskId, 'c1');
    expect(elegida?.description, isNull);
  });

  testWidgets('si no está en el catálogo ofrece crearla', (tester) async {
    await abrir(tester);
    await tester.enterText(
        find.byKey(const ValueKey('buscar-tarea')), '  Cambiar   filtro de aire ');
    await tester.pumpAndSettle();
    expect(find.text('Crear «Cambiar filtro de aire»'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('crear-tarea')));
    await tester.pumpAndSettle();
    expect(elegida?.taskId, isNull);
    expect(elegida?.description, 'Cambiar filtro de aire');
  });

  testWidgets('no ofrece crear una tarea que ya existe (aunque esté en la orden)',
      (tester) async {
    await abrir(tester, enLaOrden: [
      {'id': 't1', 'taskId': 'c2'},
    ]);
    await tester.enterText(find.byKey(const ValueKey('buscar-tarea')), 'revisar BUJÍAS');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('crear-tarea')), findsNothing);
    expect(find.text('Esa tarea ya está en la orden.'), findsOneWidget);
  });
}
