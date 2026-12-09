import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

Future<ContatoParaCartao?> escolherContatoParaEnviar(BuildContext context) {
  return showModalBottomSheet<ContatoParaCartao>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _EscolherContato(),
  );
}

Future<({Lugar lugar, bool salvarComoEmpresa})?> escolherLocalParaEnviar(BuildContext context) {
  return showModalBottomSheet<({Lugar lugar, bool salvarComoEmpresa})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _EscolherLocal(),
  );
}

class _EscolherContato extends StatefulWidget {
  const _EscolherContato();

  @override
  State<_EscolherContato> createState() => _EscolherContatoState();
}

class _EscolherContatoState extends State<_EscolherContato> {
  final _busca = TextEditingController();
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  Timer? _espera;
  List<ContatoParaCartao> _achados = [];
  bool _buscando = false;

  @override
  void dispose() {
    _espera?.cancel();
    _busca.dispose();
    _nome.dispose();
    _telefone.dispose();
    super.dispose();
  }

  void _aoDigitar(String termo) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 350), () async {
      if (termo.trim().length < 2) {
        setState(() => _achados = []);
        return;
      }
      setState(() => _buscando = true);
      try {
        final achados = await EcoApi.instancia.contatosParaCartao(termo.trim());
        if (mounted) setState(() => _achados = achados);
      } on ApiException catch (e) {
        if (mounted) mostrarAviso(context, e.mensagem);
      } finally {
        if (mounted) setState(() => _buscando = false);
      }
    });
  }

  void _enviarDigitado() {
    final nome = _nome.text.trim();
    final telefone = _telefone.text.replaceAll(RegExp(r'\D'), '');
    if (nome.isEmpty || telefone.length < 10) {
      mostrarAviso(context, 'Informe o nome e o número com DDD.');
      return;
    }
    Navigator.pop(context, ContatoParaCartao(nome: nome, telefone: telefone));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Enviar contato', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: _busca,
              onChanged: _aoDigitar,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Buscar nos contatos',
                suffixIcon: _buscando ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))) : null,
              ),
            ),
            for (final contato in _achados)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.account_circle, color: c.destaque, size: 32),
                title: Text(contato.nome),
                subtitle: Text(telefoneFormatado(contato.telefone)),
                onTap: () => Navigator.pop(context, contato),
              ),
            const SizedBox(height: 18),
            Text('Ou digite', style: TextStyle(color: c.textoSuave, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(controller: _nome, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(hintText: 'Nome')),
            const SizedBox(height: 8),
            TextField(controller: _telefone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'Número com DDD')),
            const SizedBox(height: 14),
            FilledButton.icon(onPressed: _enviarDigitado, icon: const Icon(Icons.send), label: const Text('Enviar contato')),
          ],
        ),
      ),
    );
  }
}

class _EscolherLocal extends StatefulWidget {
  const _EscolherLocal();

  @override
  State<_EscolherLocal> createState() => _EscolherLocalState();
}

class _EscolherLocalState extends State<_EscolherLocal> {
  final _busca = TextEditingController();
  Timer? _espera;
  Lugar? _daEmpresa;
  bool _podeSalvar = false;
  bool _salvarComoEmpresa = false;
  bool _carregandoEmpresa = true;
  bool _buscando = false;
  bool _localizando = false;
  bool _semResultado = false;
  List<Lugar> _achados = [];

  @override
  void initState() {
    super.initState();
    _carregarEmpresa();
  }

  @override
  void dispose() {
    _espera?.cancel();
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregarEmpresa() async {
    try {
      final r = await EcoApi.instancia.localDaEmpresa();
      if (mounted) {
        setState(() {
          _daEmpresa = r.local;
          _podeSalvar = r.podeSalvar;
        });
      }
    } on ApiException catch (_) {
    } finally {
      if (mounted) setState(() => _carregandoEmpresa = false);
    }
  }

  void _aoDigitar(String termo) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 600), () async {
      if (termo.trim().length < 4) {
        setState(() {
          _achados = [];
          _semResultado = false;
        });
        return;
      }
      setState(() => _buscando = true);
      try {
        final achados = await EcoApi.instancia.buscarEndereco(termo.trim());
        if (mounted) {
          setState(() {
            _achados = achados;
            _semResultado = achados.isEmpty;
          });
        }
      } catch (_) {
        if (mounted) mostrarAviso(context, 'Não foi possível buscar o endereço agora.');
      } finally {
        if (mounted) setState(() => _buscando = false);
      }
    });
  }

  Future<void> _minhaLocalizacao() async {
    setState(() => _localizando = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) mostrarAviso(context, 'Ligue a localização do celular.');
        return;
      }
      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied || permissao == LocationPermission.deniedForever) {
        if (mounted) mostrarAviso(context, 'Permita o acesso à localização nos ajustes do celular.');
        return;
      }
      final ponto = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)));
      final lugar = await EcoApi.instancia.lugarDoPonto(ponto.latitude, ponto.longitude);
      if (mounted) _escolher(lugar, salvarComoEmpresa: false);
    } catch (_) {
      if (mounted) mostrarAviso(context, 'Não foi possível pegar a sua localização.');
    } finally {
      if (mounted) setState(() => _localizando = false);
    }
  }

  void _escolher(Lugar lugar, {bool? salvarComoEmpresa}) {
    Navigator.pop(context, (lugar: lugar, salvarComoEmpresa: salvarComoEmpresa ?? (_podeSalvar && _salvarComoEmpresa)));
  }

  Widget _opcao({required IconData icone, required Color cor, required String titulo, String subtitulo = '', VoidCallback? aoTocar, Widget? fim}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: cor.withValues(alpha: .14), shape: BoxShape.circle),
        child: Icon(icone, color: cor),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitulo.isEmpty ? null : Text(subtitulo, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: fim,
      onTap: aoTocar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final empresa = _daEmpresa;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Enviar localização', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (_carregandoEmpresa)
              const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()))
            else if (empresa != null)
              _opcao(
                icone: Icons.storefront_outlined,
                cor: c.destaque,
                titulo: empresa.nome.isNotEmpty ? empresa.nome : 'Endereço da empresa',
                subtitulo: empresa.endereco,
                aoTocar: () => _escolher(empresa, salvarComoEmpresa: false),
              ),
            _opcao(
              icone: Icons.my_location,
              cor: const Color(0xFF1FA855),
              titulo: 'Minha localização atual',
              subtitulo: 'Usa o GPS do celular',
              aoTocar: _localizando ? null : _minhaLocalizacao,
              fim: _localizando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _busca,
              onChanged: _aoDigitar,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Outro endereço',
                suffixIcon: _buscando ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))) : null,
              ),
            ),
            if (_semResultado)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Nenhum endereço encontrado. Tente com rua, número e cidade.', style: TextStyle(color: c.textoSuave)),
              ),
            if (_podeSalvar && _achados.isNotEmpty)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _salvarComoEmpresa,
                onChanged: (v) => setState(() => _salvarComoEmpresa = v ?? false),
                title: const Text('Usar como endereço da empresa'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            for (final lugar in _achados)
              _opcao(
                icone: Icons.location_on_outlined,
                cor: const Color(0xFFE0556B),
                titulo: lugar.nome.isNotEmpty ? lugar.nome : lugar.endereco,
                subtitulo: lugar.nome.isNotEmpty ? lugar.endereco : '',
                aoTocar: () => _escolher(lugar),
              ),
          ],
        ),
      ),
    );
  }
}
