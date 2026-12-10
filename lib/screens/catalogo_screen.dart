import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

const _maxFotos = 5;
const _maxItensPorEnvio = 10;
final _compacto = FilledButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14));

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key, required this.perfil});

  final Perfil perfil;

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _busca = TextEditingController();
  List<ItemDoCatalogo> _itens = [];
  List<String> _categorias = [];
  bool _podeEditar = false;
  bool _carregando = true;
  String? _erro;
  String _categoria = '';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final r = await EcoApi.instancia.catalogo();
      if (!mounted) return;
      setState(() {
        _itens = r.itens;
        _categorias = r.categorias;
        _podeEditar = r.podeEditar;
        _erro = null;
        if (_categoria.isNotEmpty && !_categorias.contains(_categoria)) _categoria = '';
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  List<ItemDoCatalogo> get _visiveis {
    final termo = _busca.text.trim().toLowerCase();
    return _itens.where((i) => (_categoria.isEmpty || i.categoria == _categoria) && (termo.isEmpty || i.textoDeBusca.contains(termo))).toList();
  }

  Future<void> _alternarDisponivel(ItemDoCatalogo item, bool disponivel) async {
    setState(() => item.disponivel = disponivel);
    try {
      await EcoApi.instancia.marcarDisponivel(item.id, disponivel);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => item.disponivel = !disponivel);
      mostrarAviso(context, e.mensagem);
    }
  }

  Future<void> _novoItem() async {
    final foto = await _tirarFoto(context, ImageSource.camera);
    if (!mounted) return;
    await _abrirEditor(null, fotoInicial: foto);
  }

  Future<void> _abrirEditor(ItemDoCatalogo? item, {({List<int> bytes, String nome})? fotoInicial}) async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditorDoItemScreen(item: item, categorias: _categorias, fotoInicial: fotoInicial),
      ),
    );
    if (mudou == true) await _carregar();
  }

  void _verItem(ItemDoCatalogo item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DetalheDoItem(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erro != null && _itens.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _erro!,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textoSuave),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: _compacto,
                onPressed: () {
                  setState(() => _carregando = true);
                  _carregar();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }
    final visiveis = _visiveis;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _podeEditar
          ? Padding(
              padding: const EdgeInsets.only(bottom: 84),
              child: FloatingActionButton.extended(onPressed: _novoItem, icon: const Icon(Icons.add_a_photo_outlined), label: const Text('Novo item')),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _carregar,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: TextField(
                  controller: _busca,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Buscar item', fillColor: c.cartao),
                ),
              ),
            ),
            if (_categorias.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    children: [
                      for (final categoria in ['', ..._categorias])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(label: Text(categoria.isEmpty ? 'Todos' : categoria), selected: _categoria == categoria, onSelected: (_) => setState(() => _categoria = categoria)),
                        ),
                    ],
                  ),
                ),
              ),
            if (visiveis.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(_itens.isEmpty ? 'Nenhum item no catálogo.' : 'Nenhum item encontrado.', style: TextStyle(color: c.textoSuave)),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 180),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 240, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .58),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) =>
                        _CartaoDoItem(item: visiveis[i], aoTocar: () => _podeEditar ? _abrirEditor(visiveis[i]) : _verItem(visiveis[i]), aoMudarDisponivel: (v) => _alternarDisponivel(visiveis[i], v)),
                    childCount: visiveis.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CartaoDoItem extends StatelessWidget {
  const _CartaoDoItem({required this.item, required this.aoTocar, required this.aoMudarDisponivel});

  final ItemDoCatalogo item;
  final VoidCallback aoTocar;
  final ValueChanged<bool> aoMudarDisponivel;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Material(
      color: c.cartao,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.linha),
      ),
      child: InkWell(
        onTap: aoTocar,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _FotoDoItem(url: item.fotosUrl.isEmpty ? '' : item.fotosUrl.first, apagada: !item.disponivel),
                  if (item.fotosUrl.length > 1)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .6), borderRadius: BorderRadius.circular(99)),
                        child: Text(
                          '${item.fotosUrl.length} fotos',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 6, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.categoria.isNotEmpty)
                      Text(
                        item.categoria.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.textoSuave, letterSpacing: .4),
                      ),
                    Text(
                      item.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, height: 1.25),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.precoTexto.isEmpty ? 'Sob consulta' : item.precoTexto,
                      style: TextStyle(fontWeight: item.precoTexto.isEmpty ? FontWeight.w500 : FontWeight.w800, color: item.precoTexto.isEmpty ? c.textoSuave : c.destaque),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Transform.scale(
                          scale: .8,
                          alignment: Alignment.centerLeft,
                          child: Switch(value: item.disponivel, onChanged: aoMudarDisponivel),
                        ),
                        Expanded(
                          child: Text(
                            item.disponivel ? 'Disponível' : 'Esgotado',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: item.disponivel ? null : Colors.red.shade400),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoDoItem extends StatelessWidget {
  const _FotoDoItem({required this.url, this.apagada = false});

  final String url;
  final bool apagada;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final vazio = Container(
      color: c.linha.withValues(alpha: .4),
      child: Icon(Icons.photo_outlined, size: 36, color: c.textoSuave),
    );
    if (url.isEmpty) return vazio;
    final imagem = Image.network(EcoApi.instancia.urlAbsoluta(url), fit: BoxFit.cover, errorBuilder: (_, _, _) => vazio);
    if (!apagada) return imagem;
    return Opacity(
      opacity: .55,
      child: ColorFiltered(colorFilter: const ColorFilter.matrix([.33, .33, .33, 0, 0, .33, .33, .33, 0, 0, .33, .33, .33, 0, 0, 0, 0, 0, 1, 0]), child: imagem),
    );
  }
}

class _DetalheDoItem extends StatelessWidget {
  const _DetalheDoItem({required this.item});

  final ItemDoCatalogo item;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.fotosUrl.isNotEmpty)
              SizedBox(
                height: 260,
                child: PageView(
                  children: [
                    for (final url in item.fotosUrl)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _FotoDoItem(url: url),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(item.nome, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              item.precoTexto.isEmpty ? 'Sob consulta' : item.precoTexto,
              style: TextStyle(fontWeight: FontWeight.w800, color: c.destaque, fontSize: 16),
            ),
            if (item.codigo.isNotEmpty) ...[const SizedBox(height: 4), Text('Código: ${item.codigo}', style: TextStyle(color: c.textoSuave))],
            if (item.descricao.trim().isNotEmpty) ...[const SizedBox(height: 10), Text(item.descricao.trim())],
            if (item.variacoes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final v in item.variacoes)
                    Chip(
                      label: Text(
                        v.nome,
                        style: TextStyle(decoration: v.disponivel ? null : TextDecoration.lineThrough, color: v.disponivel ? null : c.textoSuave),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<({List<int> bytes, String nome})?> _tirarFoto(BuildContext context, ImageSource origem) async {
  try {
    final foto = await ImagePicker().pickImage(source: origem, imageQuality: 85, maxWidth: 2000);
    if (foto == null) return null;
    return (bytes: await foto.readAsBytes(), nome: foto.name);
  } catch (_) {
    if (context.mounted) mostrarAviso(context, 'Não foi possível abrir a câmera.');
    return null;
  }
}

class _Variacao {
  _Variacao(String nome, this.disponivel) : nome = TextEditingController(text: nome);

  final TextEditingController nome;
  bool disponivel;
}

class EditorDoItemScreen extends StatefulWidget {
  const EditorDoItemScreen({super.key, required this.item, required this.categorias, this.fotoInicial});

  final ItemDoCatalogo? item;
  final List<String> categorias;
  final ({List<int> bytes, String nome})? fotoInicial;

  @override
  State<EditorDoItemScreen> createState() => _EditorDoItemScreenState();
}

class _EditorDoItemScreenState extends State<EditorDoItemScreen> {
  final _nome = TextEditingController();
  final _categoria = TextEditingController();
  final _preco = TextEditingController();
  final _codigo = TextEditingController();
  final _descricao = TextEditingController();
  final _variacoes = <_Variacao>[];
  final _fotosNovas = <({List<int> bytes, String nome})>[];
  List<String> _fotos = [];
  List<String> _fotosUrl = [];
  int _id = 0;
  bool _disponivel = true;
  bool _salvando = false;
  bool _salvo = false;
  bool _mudou = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _id = item.id;
      _nome.text = item.nome;
      _categoria.text = item.categoria;
      _preco.text = item.precoCampo;
      _codigo.text = item.codigo;
      _descricao.text = item.descricao;
      _disponivel = item.disponivel;
      _fotos = [...item.fotos];
      _fotosUrl = [...item.fotosUrl];
      _variacoes.addAll(item.variacoes.map((v) => _Variacao(v.nome, v.disponivel)));
    }
    if (widget.fotoInicial != null) _fotosNovas.add(widget.fotoInicial!);
  }

  @override
  void dispose() {
    for (final controle in [_nome, _categoria, _preco, _codigo, _descricao, ..._variacoes.map((v) => v.nome)]) {
      controle.dispose();
    }
    super.dispose();
  }

  int get _totalDeFotos => _fotos.length + _fotosNovas.length;

  Future<void> _adicionarFoto() async {
    final origem = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Câmera'), onTap: () => Navigator.pop(contexto, ImageSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Galeria'), onTap: () => Navigator.pop(contexto, ImageSource.gallery)),
          ],
        ),
      ),
    );
    if (origem == null || !mounted) return;
    final foto = await _tirarFoto(context, origem);
    if (foto != null && mounted) setState(() => _fotosNovas.add(foto));
  }

  Future<void> _salvar() async {
    if (_nome.text.trim().isEmpty) {
      mostrarAviso(context, 'Informe o nome do item.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _salvando = true);
    try {
      final salvo = await EcoApi.instancia.salvarItemDoCatalogo(
        id: _id,
        campos: {
          'nome': _nome.text.trim(),
          'categoria': _categoria.text.trim(),
          'preco': _preco.text.trim(),
          'codigo': _codigo.text.trim(),
          'descricao': _descricao.text.trim(),
          'variacoes': jsonEncode(_variacoes.where((v) => v.nome.text.trim().isNotEmpty).map((v) => {'nome': v.nome.text.trim(), 'disponivel': v.disponivel}).toList()),
          if (_disponivel) 'disponivel': '1',
        },
        fotosMantidas: _fotos,
        fotosNovas: _fotosNovas,
      );
      if (!mounted) return;
      setState(() {
        _id = salvo.id;
        _fotos = salvo.fotos;
        _fotosUrl = salvo.fotosUrl;
        _fotosNovas.clear();
        _mudou = true;
        _salvo = true;
      });
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _salvo = false);
      });
    } on ApiException catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir item?'),
        content: Text('"${_nome.text.trim()}" sai do catálogo e as fotos dele são apagadas.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
          FilledButton.icon(
            style: _compacto.merge(FilledButton.styleFrom(backgroundColor: Colors.red.shade600)),
            onPressed: () => Navigator.pop(contexto, true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;
    try {
      await EcoApi.instancia.excluirItemDoCatalogo(_id);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  Widget _miniatura({required Widget imagem, required VoidCallback aoTirar, bool capa = false}) {
    final c = context.cores;
    return Container(
      width: 84,
      height: 84,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.linha),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imagem,
          Positioned(
            top: 3,
            right: 3,
            child: InkWell(
              onTap: aoTirar,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: .65), shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 15, color: Colors.white),
              ),
            ),
          ),
          if (capa)
            Positioned(
              left: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: c.marca, borderRadius: BorderRadius.circular(99)),
                child: const Text(
                  'Capa',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) Navigator.pop(context, _mudou);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_id > 0 ? 'Editar item' : 'Novo item'),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white, disabledForegroundColor: Colors.white70),
                onPressed: _salvando ? null : _salvar,
                icon: _salvando ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(_salvo ? Icons.check : Icons.save_outlined),
                label: Text(_salvo ? 'Salvo' : 'Salvar', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            if (_id > 0)
              IconButton(
                onPressed: _excluir,
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline, color: Colors.white),
              ),
            const SizedBox(width: 4),
          ],
        ),
        body: Theme(
          data: Theme.of(context).copyWith(inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(fillColor: c.cartao)),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              SizedBox(
                height: 84,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var i = 0; i < _fotos.length; i++)
                      _miniatura(
                        imagem: Image.network(EcoApi.instancia.urlAbsoluta(_fotosUrl.length > i ? _fotosUrl[i] : _fotos[i]), fit: BoxFit.cover),
                        capa: i == 0,
                        aoTirar: () => setState(() {
                          _fotos.removeAt(i);
                          if (_fotosUrl.length > i) _fotosUrl.removeAt(i);
                        }),
                      ),
                    for (var i = 0; i < _fotosNovas.length; i++)
                      _miniatura(
                        imagem: Image.memory(Uint8List.fromList(_fotosNovas[i].bytes), fit: BoxFit.cover),
                        capa: _fotos.isEmpty && i == 0,
                        aoTirar: () => setState(() => _fotosNovas.removeAt(i)),
                      ),
                    if (_totalDeFotos < _maxFotos)
                      InkWell(
                        onTap: _adicionarFoto,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.linha),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: c.textoSuave),
                              const SizedBox(height: 4),
                              Text('Foto', style: TextStyle(fontSize: 12, color: c.textoSuave)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nome,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              Autocomplete<String>(
                initialValue: TextEditingValue(text: _categoria.text),
                optionsBuilder: (valor) => widget.categorias.where((cat) => cat.toLowerCase().contains(valor.text.toLowerCase())),
                onSelected: (valor) => _categoria.text = valor,
                fieldViewBuilder: (_, controle, foco, _) {
                  controle.addListener(() => _categoria.text = controle.text);
                  return TextField(
                    controller: controle,
                    focusNode: foco,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _preco,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Preço', hintText: 'Sob consulta'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _codigo,
                      decoration: const InputDecoration(labelText: 'Código'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descricao,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Descrição'),
              ),
              const SizedBox(height: 18),
              Text(
                'Variações',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.textoSuave),
              ),
              for (final v in _variacoes)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: v.nome,
                          decoration: const InputDecoration(hintText: 'Ex.: Preto · M'),
                        ),
                      ),
                      Switch(value: v.disponivel, onChanged: (valor) => setState(() => v.disponivel = valor)),
                      IconButton(
                        tooltip: 'Tirar variação',
                        onPressed: () => setState(() {
                          _variacoes.remove(v);
                          v.nome.dispose();
                        }),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(onPressed: () => setState(() => _variacoes.add(_Variacao('', true))), icon: const Icon(Icons.add), label: const Text('Adicionar variação')),
              ),
              const SizedBox(height: 6),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Disponível'), value: _disponivel, onChanged: (valor) => setState(() => _disponivel = valor)),
            ],
          ),
        ),
      ),
    );
  }
}

Future<List<int>?> escolherItensDoCatalogo(BuildContext context) {
  return showModalBottomSheet<List<int>>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => const _EscolherItens());
}

class _EscolherItens extends StatefulWidget {
  const _EscolherItens();

  @override
  State<_EscolherItens> createState() => _EscolherItensState();
}

class _EscolherItensState extends State<_EscolherItens> {
  final _busca = TextEditingController();
  final _marcados = <int>[];
  List<ItemDoCatalogo> _itens = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    EcoApi.instancia
        .catalogo()
        .then((r) {
          if (mounted) setState(() => _itens = r.itens);
        })
        .catchError((Object e) {
          if (mounted) mostrarAviso(context, e is ApiException ? e.mensagem : 'Não foi possível abrir o catálogo.');
        })
        .whenComplete(() {
          if (mounted) setState(() => _carregando = false);
        });
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  void _alternar(ItemDoCatalogo item) {
    setState(() {
      if (_marcados.contains(item.id)) {
        _marcados.remove(item.id);
      } else if (_marcados.length < _maxItensPorEnvio) {
        _marcados.add(item.id);
      } else {
        mostrarAviso(context, 'Até $_maxItensPorEnvio itens por vez.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final termo = _busca.text.trim().toLowerCase();
    final visiveis = _itens.where((i) => termo.isEmpty || i.textoDeBusca.contains(termo)).toList();
    return SizedBox(
      height: MediaQuery.of(context).size.height * .82,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Enviar do catálogo', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
              controller: _busca,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar item'),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : visiveis.isEmpty
                  ? Center(
                      child: Text(_itens.isEmpty ? 'Nenhum item no catálogo.' : 'Nenhum item encontrado.', style: TextStyle(color: c.textoSuave)),
                    )
                  : ListView(
                      children: [
                        for (final item in visiveis)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _marcados.contains(item.id),
                            onChanged: (_) => _alternar(item),
                            secondary: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: _FotoDoItem(url: item.fotosUrl.isEmpty ? '' : item.fotosUrl.first, apagada: !item.disponivel),
                              ),
                            ),
                            title: Text(item.nome, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              [item.precoTexto.isEmpty ? 'Sob consulta' : item.precoTexto, if (!item.disponivel) 'Esgotado'].join(' · '),
                              style: TextStyle(color: item.disponivel ? null : Colors.red.shade400),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _marcados.isEmpty ? null : () => Navigator.pop(context, [..._marcados]),
              icon: const Icon(Icons.send),
              label: Text(_marcados.isEmpty ? 'Escolha os itens' : 'Enviar ${_marcados.length} ${_marcados.length == 1 ? 'item' : 'itens'}'),
            ),
          ],
        ),
      ),
    );
  }
}
