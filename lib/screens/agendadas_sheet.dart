import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

String formatarDataAgendadaApp(DateTime? d) {
  if (d == null) return '';
  return DateFormat("dd/MM 'às' HH:mm", 'pt_BR').format(d);
}

String formatarParaServidorAgendada(DateTime d) {
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${pad(d.month)}-${pad(d.day)} ${pad(d.hour)}:${pad(d.minute)}:00';
}

Future<({List<MensagemAgendada> agendadas, String aviso, bool limpouTexto})?> mostrarAgendarMensagemSheet(
  BuildContext context, {
  required int conversaId,
  required String textoInicial,
  required bool whatsappOficial,
  String citaWaId = '',
  MensagemAgendada? editar,
}) {
  return showModalBottomSheet<({List<MensagemAgendada> agendadas, String aviso, bool limpouTexto})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PainelAgendarMensagem(
      conversaId: conversaId,
      textoInicial: textoInicial,
      whatsappOficial: whatsappOficial,
      citaWaId: citaWaId,
      editar: editar,
    ),
  );
}

Future<({List<MensagemAgendada> agendadas, bool recarregarMensagens, MensagemAgendada? editar})?> mostrarListaAgendadasSheet(
  BuildContext context, {
  required List<MensagemAgendada> agendadas,
}) {
  return showModalBottomSheet<({List<MensagemAgendada> agendadas, bool recarregarMensagens, MensagemAgendada? editar})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PainelListaAgendadas(agendadasIniciais: agendadas),
  );
}

class _PainelAgendarMensagem extends StatefulWidget {
  const _PainelAgendarMensagem({
    required this.conversaId,
    required this.textoInicial,
    required this.whatsappOficial,
    required this.citaWaId,
    this.editar,
  });

  final int conversaId;
  final String textoInicial;
  final bool whatsappOficial;
  final String citaWaId;
  final MensagemAgendada? editar;

  @override
  State<_PainelAgendarMensagem> createState() => _PainelAgendarMensagemState();
}

class _PainelAgendarMensagemState extends State<_PainelAgendarMensagem> {
  late final TextEditingController _texto;
  late DateTime _quando;
  late bool _cancelarSeResponder;
  List<int>? _arquivoBytes;
  String? _arquivoNome;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final ed = widget.editar;
    _texto = TextEditingController(text: ed != null ? ed.conteudo : widget.textoInicial);
    _quando = ed?.agendadoPara ?? _padraoUmaHora();
    _cancelarSeResponder = ed?.cancelarSeResponder ?? false;
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  DateTime _padraoUmaHora() {
    final base = DateTime.now().add(const Duration(hours: 1));
    final resto = base.minute % 5;
    final ajuste = resto == 0 ? 0 : (5 - resto);
    final alvo = base.add(Duration(minutes: ajuste));
    return DateTime(alvo.year, alvo.month, alvo.day, alvo.hour, alvo.minute);
  }

  void _aplicarAtalho(String qual) {
    final agora = DateTime.now();
    setState(() {
      if (qual == '1h') {
        _quando = _padraoUmaHora();
      } else if (qual == 'amanha9') {
        final amanha = agora.add(const Duration(days: 1));
        _quando = DateTime(amanha.year, amanha.month, amanha.day, 9, 0);
      } else if (qual == 'segunda9') {
        final dias = (8 - agora.weekday) % 7;
        final seg = agora.add(Duration(days: dias == 0 ? 7 : dias));
        _quando = DateTime(seg.year, seg.month, seg.day, 9, 0);
      }
    });
  }

  Future<void> _escolherDataHora() async {
    final agora = DateTime.now();
    final inicial = _quando.isAfter(agora) ? _quando : agora;
    final data = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(agora.year, agora.month, agora.day),
      lastDate: DateTime(agora.year + 2, 12, 31),
      locale: const Locale('pt', 'BR'),
    );
    if (data == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _quando.hour, minute: _quando.minute),
    );
    if (hora == null || !mounted) return;
    setState(() {
      _quando = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
    });
  }

  Future<void> _escolherArquivo() async {
    final arquivos = await FilePicker.pickFiles();
    if (arquivos.isEmpty || !mounted) return;
    final f = arquivos.first;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    setState(() {
      _arquivoBytes = bytes;
      _arquivoNome = f.name;
    });
  }

  Future<void> _salvar() async {
    final ed = widget.editar;
    final txt = _texto.text.trim();
    if (_quando.isBefore(DateTime.now().add(const Duration(seconds: 30)))) {
      mostrarAviso(context, 'Escolha uma data e horário no futuro.');
      return;
    }
    if (ed == null && _arquivoBytes == null && txt.isEmpty) {
      mostrarAviso(context, 'Escreva a mensagem ou anexe um arquivo.');
      return;
    }
    if (ed != null && ed.tipo == 'texto' && txt.isEmpty) {
      mostrarAviso(context, 'O texto da mensagem não pode ficar vazio.');
      return;
    }

    setState(() => _salvando = true);
    try {
      final quandoStr = formatarParaServidorAgendada(_quando);
      if (ed != null) {
        final lista = await EcoApi.instancia.editarMensagemAgendada(
          ed.id,
          texto: txt,
          agendadoPara: quandoStr,
          cancelarSeResponder: _cancelarSeResponder,
        );
        if (mounted) {
          Navigator.of(context).pop((agendadas: lista, aviso: 'Agendamento atualizado.', limpouTexto: false));
        }
      } else {
        final r = await EcoApi.instancia.agendarMensagem(
          widget.conversaId,
          texto: txt,
          agendadoPara: quandoStr,
          cancelarSeResponder: _cancelarSeResponder,
          citaWaId: widget.citaWaId,
          bytes: _arquivoBytes,
          nomeArquivo: _arquivoNome,
        );
        if (mounted) {
          final aviso = r.avisoJanela.isNotEmpty ? r.avisoJanela : 'Mensagem agendada para ${formatarDataAgendadaApp(_quando)}.';
          Navigator.of(context).pop((agendadas: r.agendadas, aviso: aviso, limpouTexto: true));
        }
      }
    } on ApiException catch (e) {
      if (mounted) {
        mostrarAviso(context, e.mensagem);
      }
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final ed = widget.editar;
    final temMidia = _arquivoNome != null || (ed != null && ed.tipo != 'texto');
    final foraJanela = widget.whatsappOficial && _quando.difference(DateTime.now()).inHours > 20;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, MediaQuery.of(context).viewInsets.bottom + 18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ed != null ? 'Editar agendamento' : 'Agendar envio',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (temMidia)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.cartao,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.linha),
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_file_rounded, size: 18, color: c.destaque),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _arquivoNome ?? ed?.midiaNome ?? ed?.tipo ?? 'Arquivo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (ed == null)
                      InkWell(
                        onTap: () => setState(() {
                          _arquivoBytes = null;
                          _arquivoNome = null;
                        }),
                        child: Icon(Icons.close, size: 18, color: c.textoSuave),
                      ),
                  ],
                ),
              ),
            TextField(
              controller: _texto,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: temMidia ? 'Legenda (opcional)' : 'Mensagem',
                hintText: 'Escreva a mensagem que será enviada…',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            if (ed == null && _arquivoNome == null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _salvando ? null : _escolherArquivo,
                  icon: const Icon(Icons.attach_file_rounded, size: 18),
                  label: const Text('Anexar foto ou arquivo'),
                ),
              ),
            const SizedBox(height: 8),
            Material(
              color: c.cartao,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.linha),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                leading: Icon(Icons.schedule_rounded, color: c.destaque),
                title: Text(formatarDataAgendadaApp(_quando), style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Toque para alterar data e horário'),
                trailing: const Icon(Icons.edit_calendar_rounded, size: 20),
                onTap: _salvando ? null : _escolherDataHora,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(label: const Text('+1 hora'), onPressed: _salvando ? null : () => _aplicarAtalho('1h')),
                ActionChip(label: const Text('Amanhã 09:00'), onPressed: _salvando ? null : () => _aplicarAtalho('amanha9')),
                ActionChip(label: const Text('Segunda 09:00'), onPressed: _salvando ? null : () => _aplicarAtalho('segunda9')),
              ],
            ),
            const SizedBox(height: 4),
            CheckboxListTile(
              value: _cancelarSeResponder,
              onChanged: _salvando ? null : (v) => setState(() => _cancelarSeResponder = v == true),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Cancelar automaticamente se o cliente responder antes', style: TextStyle(fontSize: 13.5)),
            ),
            if (foraJanela)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: corAlerta.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Atenção: este horário passa da janela de 24h da API oficial da Meta e o envio pode ser bloqueado se o cliente não responder antes.',
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.schedule_send_rounded),
              label: Text(ed != null ? 'Salvar alterações' : 'Agendar envio'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PainelListaAgendadas extends StatefulWidget {
  const _PainelListaAgendadas({required this.agendadasIniciais});

  final List<MensagemAgendada> agendadasIniciais;

  @override
  State<_PainelListaAgendadas> createState() => _PainelListaAgendadasState();
}

class _PainelListaAgendadasState extends State<_PainelListaAgendadas> {
  late List<MensagemAgendada> _lista;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _lista = List.of(widget.agendadasIniciais);
  }

  Future<void> _cancelar(MensagemAgendada item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar agendamento?'),
        content: Text('A mensagem programada para ${formatarDataAgendadaApp(item.agendadoPara)} não será enviada.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Cancelar envio')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      final nova = await EcoApi.instancia.cancelarMensagemAgendada(item.id);
      if (!mounted) return;
      if (nova.isEmpty) {
        Navigator.of(context).pop((agendadas: nova, recarregarMensagens: false, editar: null));
      } else {
        setState(() => _lista = nova);
      }
    } on ApiException catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _enviarAgora(MensagemAgendada item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enviar agora?'),
        content: const Text('A mensagem será enviada imediatamente ao contato.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Enviar agora')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      final nova = await EcoApi.instancia.enviarMensagemAgendadaAgora(item.id);
      if (mounted) {
        Navigator.of(context).pop((agendadas: nova, recarregarMensagens: true, editar: null));
      }
    } on ApiException catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _lista.length == 1 ? '1 mensagem agendada' : '${_lista.length} mensagens agendadas',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.55),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final item = _lista[i];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.cartao,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.linha),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.schedule_rounded, size: 15, color: c.destaque),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${formatarDataAgendadaApp(item.agendadoPara)} · ${item.autorNome}',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.destaque),
                              ),
                            ),
                          ],
                        ),
                        if (item.cancelarSeResponder)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text('Cancela automaticamente se o cliente responder antes', style: TextStyle(fontSize: 11.5, color: c.textoSuave)),
                          ),
                        const SizedBox(height: 6),
                        Text(item.resumo, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: _ocupado
                                  ? null
                                  : () => Navigator.of(context).pop((agendadas: _lista, recarregarMensagens: false, editar: item)),
                              child: const Text('Editar'),
                            ),
                            TextButton(
                              onPressed: _ocupado ? null : () => _enviarAgora(item),
                              child: const Text('Enviar agora'),
                            ),
                            TextButton(
                              onPressed: _ocupado ? null : () => _cancelar(item),
                              style: TextButton.styleFrom(foregroundColor: corCritica),
                              child: const Text('Cancelar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
