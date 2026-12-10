import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sent/models.dart';
import 'package:sent/screens/catalogo_screen.dart';
import 'package:sent/theme.dart';

final _item = <String, dynamic>{
  'id': 1,
  'nome': 'Lavadora 12 kg',
  'codigo': 'LAV-12',
  'categoria': 'Lavanderia',
  'descricao': 'Abertura frontal, 14 programas.',
  'preco': 2149.0,
  'preco_texto': r'R$ 2.149,00',
  'preco_campo': '2.149,00',
  'variacoes': [
    {'nome': 'Branca', 'disponivel': true},
    {'nome': 'Inox', 'disponivel': false},
  ],
  'fotos': ['/uploads/catalogo/aa5f.jpg?e=1765400000&s=0123456789abcdef0123456789abcdef'],
  'fotos_url': ['https://demo.sent.app.br/uploads/catalogo/aa5f.jpg?e=1765400000&s=0123456789abcdef0123456789abcdef'],
  'disponivel': true,
};

Widget _app(Widget filho) => MaterialApp(
  theme: temaEco(Brightness.light),
  locale: const Locale('pt', 'BR'),
  supportedLocales: const [Locale('pt', 'BR')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: filho,
);

void main() {
  test('lê o item e guarda o caminho da foto sem a assinatura', () {
    final item = ItemDoCatalogo.deJson(_item);
    expect(item.fotos, ['/uploads/catalogo/aa5f.jpg']);
    expect(item.fotosUrl.single, contains('&s='));
    expect(item.variacoes.last.disponivel, isFalse);
    expect(item.textoDeBusca, contains('lav-12'));
  });

  test('perfil liga o catálogo e o admin pelo servidor', () {
    final perfil = Perfil.deJson({
      'usuario': {'id': 1, 'nome': 'Teste', 'areas': {'sac': true, 'site': true}},
      'escritorio': {'nome': 'Demo', 'url': 'https://demo.sent.app.br'},
      'modulos': {'catalogo': true},
    });
    expect(perfil.catalogo, isTrue);
    expect(perfil.usuario.site, isTrue);
    final semCatalogo = Perfil.deJson({
      'usuario': {'id': 1, 'nome': 'Teste'},
      'escritorio': {'nome': 'Demo', 'url': 'https://demo.sent.app.br'},
    });
    expect(semCatalogo.catalogo, isFalse);
  });

  testWidgets('editor cabe no celular e salvar fica no topo', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final item = ItemDoCatalogo.deJson({..._item, 'fotos': [], 'fotos_url': []});
    await tester.pumpWidget(_app(EditorDoItemScreen(item: item, categorias: const ['Lavanderia', 'Cozinha'])));
    await tester.pumpAndSettle();
    expect(find.text('Editar item'), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.byTooltip('Excluir'), findsOneWidget);
    expect(find.text('LAV-12'), findsOneWidget);
    expect(find.text('Inox'), findsOneWidget);
    await tester.tap(find.text('Adicionar variação'));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('item novo não mostra a lixeira', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const EditorDoItemScreen(item: null, categorias: [])));
    await tester.pumpAndSettle();
    expect(find.text('Novo item'), findsOneWidget);
    expect(find.byTooltip('Excluir'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
