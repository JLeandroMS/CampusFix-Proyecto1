import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusfix/ui/auth_page.dart';
import 'package:campusfix/ui/common.dart';

void main() {
  test('los nombres admiten tildes y distinguen un identificador', () {
    expect(validatePersonName('María-José O’Neill'), isNull);
    expect(validatePersonName('kasjdkasd213hsk'), isNotNull);
    expect(personLabel('kasjdkasd213hsk', 'otro'), 'Nombre pendiente');
    expect(personLabel('abcdef', 'abcdef'), 'Nombre pendiente');
  });
  testWidgets('registro limpia el correo y excluye espacios del mínimo', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
    await tester.tap(find.text('Registrarme como reportante'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), ' alu mno@ucr.ac.cr ');
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      'alumno@ucr.ac.cr',
    );
    await tester.enterText(fields.at(2), 'abc     ');
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();
    expect(
      find.text('La contraseña requiere 8 caracteres sin contar espacios.'),
      findsOneWidget,
    );
  });
  for (final size in [
    const Size(360, 800),
    const Size(768, 1024),
    const Size(1440, 900),
  ]) {
    testWidgets('acceso responsivo y validación ${size.width}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: AuthPage()));
      await tester.tap(find.text('Ingresar'));
      await tester.pump();
      expect(find.text('Ingrese un correo válido.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
