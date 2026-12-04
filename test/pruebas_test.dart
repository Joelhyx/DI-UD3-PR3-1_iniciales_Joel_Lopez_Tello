import 'package:creador_personaje_rpg/components/ObjetoModelo.dart';
import 'package:creador_personaje_rpg/components/Personaje.dart';
import 'package:creador_personaje_rpg/pantallas/pantalla1.dart';
import 'package:creador_personaje_rpg/pantallas/pantalla2.dart';
import 'package:creador_personaje_rpg/pantallas/pantalla3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  // setUpAll ejecuta este bloque una sola vez antes de todas las pruebas.
  setUpAll(() {
    // Desactiva las descargas en tiempo de ejecución para que los tests
    // no dependan de Internet ni de la disponibilidad del servicio de fuentes.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // setUp ejecuta este bloque antes de cada test() y testWidgets().
  setUp(() {
    // Restablece el estado estático compartido para que una prueba no afecte
    // al resultado de la siguiente.
    Personaje.reiniciar();
  });

  // El caso P06 es una prueba de integración manual descrita en el plan:
  // se recorren las pantallas, se revisa el resumen y se finaliza la creación.

  // =========================================================================
  // 1. PRUEBAS UNITARIAS (2 pruebas)
  // =========================================================================
  // group() reúne pruebas relacionadas para identificarlas en la salida.
  group('1. Pruebas Unitarias', () {
    // Caso P04: verifica que el método de reinicio borra los datos y restaura
    // los valores predeterminados del personaje.
    test('P04 - Unitaria 1: Personaje.reiniciar() restablece valores base', () {
      // Simula un personaje que ya contiene datos introducidos por el usuario.
      Personaje.nombre = 'Legolas';
      Personaje.razaNombre = 'Elfo';
      Personaje.claseNombre = 'Mago';
      Personaje.atributosFisicos['fuerza'] = 15;

      // Ejecuta el método cuya lógica se está probando.
      Personaje.reiniciar();

      // expect compara el valor real (primer parámetro) con el esperado
      // (segundo parámetro). Las cadenas deben quedar vacías.
      expect(Personaje.nombre, '');
      expect(Personaje.razaNombre, '');
      expect(Personaje.claseNombre, '');

      // La Fuerza vuelve a su base física, que es 8.
      expect(Personaje.atributosFisicos['fuerza'], 8);

      // isEmpty comprueba que la lista de objetos equipados esté vacía.
      expect(Personaje.equipados, isEmpty);
    });

    // Caso P05: verifica que la fábrica fromJson convierte correctamente
    // los campos del mapa en un objeto ObjetoModelo.
    test(
      'P05 - Unitaria 2: ObjetoModelo.fromJson lee nombre y bonificadores',
      () {
        // El mapa representa los datos de un objeto tal como podrían venir
        // de un archivo JSON. Cada clave identifica un campo del objeto.
        final objeto = ObjetoModelo.fromJson({
          'id': 'baston',
          'nombre': 'Bastón mágico',
          'tipo': 'Arma',
          'descripcion': 'Canaliza energía mágica.',
          'bonificadores': {'inteligencia': 1},
          'clases_permitidas': ['mago'],
        });

        // Comprueba que se ha copiado el nombre desde el mapa.
        expect(objeto.nombre, 'Bastón mágico');

        // Comprueba que el bono numérico se ha guardado bajo la clave
        // "inteligencia".
        expect(objeto.bonificadores['inteligencia'], 1);
      },
    );
  });

  // =========================================================================
  // 2. PRUEBAS DE WIDGETS (3 pruebas)
  // testWidgets construye la interfaz y permite simular acciones con tester.
  // =========================================================================
  group('2. Pruebas de Widgets', () {
    // Caso P01: comprueba que no se puede continuar sin escribir un nombre.
    testWidgets('P01 - Widget 1: Nombre vacío en Pantalla 1', (tester) async {
      // pumpWidget crea el árbol de widgets mínimo necesario para mostrar
      // Pantalla1 dentro de una aplicación Material.
      await tester.pumpWidget(const MaterialApp(home: Pantalla1()));

      // Espera a que terminen las animaciones y tareas de carga pendientes.
      await tester.pumpAndSettle();

      // find.text localiza el texto exacto del botón.
      // ensureVisible desplaza la pantalla si el botón está fuera de vista.
      await tester.ensureVisible(find.text('Siguiente'));

      // tap simula que el usuario pulsa el botón localizado.
      await tester.tap(find.text('Siguiente'));

      // pump dibuja un nuevo frame para que aparezca el SnackBar de validación.
      await tester.pump();

      // Comprueba que la pantalla muestra el mensaje de nombre obligatorio.
      expect(
        find.text('Por favor, escribe un nombre para tu personaje.'),
        findsOneWidget,
      );

      // Comprueba que la validación impidió navegar a otra pantalla.
      expect(find.byType(Pantalla1), findsOneWidget);
    });

    // Caso P02: comprueba el valor máximo de Fuerza y el descuento de puntos.
    testWidgets(
      'P02 - Widget 2: Pulsar (+) en Fuerza sube hasta 15 y descuenta puntos',
      (tester) async {
        // Amplía el tamaño lógico de la ventana para que los controles de
        // atributos sean accesibles en el entorno de pruebas.
        tester.view.physicalSize = const Size(800, 1600);

        // Un píxel físico equivale a un píxel lógico en esta prueba.
        tester.view.devicePixelRatio = 1;

        // Restaura el tamaño y la escala al terminar para no afectar a otros tests.
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Construye Pantalla2 como pantalla principal de una aplicación Material.
        await tester.pumpWidget(const MaterialApp(home: Pantalla2()));

        // Espera a que carguen las clases y se estabilice la interfaz.
        await tester.pumpAndSettle();

        // widgetWithIcon busca un IconButton que contenga el icono de suma.
        // El primero corresponde al botón + de Fuerza.
        final botonesMas = find.widgetWithIcon(IconButton, Icons.add);

        // Fuerza empieza en 8; siete incrementos deben llevarla a 15.
        for (int i = 0; i < 7; i++) {
          // Simula una pulsación y luego dibuja el nuevo estado de la pantalla.
          await tester.tap(botonesMas.first);
          await tester.pump();
        }

        // Comprueba que se alcanzó el máximo de Fuerza.
        expect(find.text('15'), findsOneWidget);

        // Quedan 5 puntos libres de los 12 iniciales.
        expect(find.text('5'), findsOneWidget);

        // onPressed es null cuando el control está deshabilitado:
        // no quedan puntos para seguir aumentando Fuerza.
        expect(tester.widget<IconButton>(botonesMas.first).onPressed, isNull);
      },
    );

    // Caso P03: comprueba que equipar el Bastón suma su bono de Inteligencia.
    testWidgets(
      'P03 - Widget 3: Equipar Bastón mágico sube Inteligencia a 11',
      (tester) async {
        // Construye la pantalla de atributos mentales e inventario.
        await tester.pumpWidget(const MaterialApp(home: Pantalla3()));

        // Espera a que se carguen los objetos desde el archivo de datos.
        await tester.pumpAndSettle();

        // Localiza los textos de los controles para equipar objetos.
        final botonesEquipar = find.text('EQUIPAR');

        // Desplaza la pantalla hasta el Bastón, que es el tercer objeto
        // del inventario y proporciona +1 a Inteligencia.
        await tester.ensureVisible(find.text('BASTÓN MÁGICO'));

        // at(2) selecciona el tercer botón EQUIPAR; los índices empiezan en 0.
        await tester.tap(botonesEquipar.at(2));

        // Actualiza la interfaz después del cambio de estado.
        await tester.pump();

        // Inteligencia parte de 10 y debe mostrarse en 11 al equipar el Bastón.
        expect(find.text('11'), findsOneWidget);
      },
    );
  });
}
