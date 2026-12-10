import 'dart:ui';

DateTime? dataDoServidor(Object? valor) {
  final texto = valor?.toString() ?? '';
  if (texto.isEmpty) {
    return null;
  }
  return DateTime.tryParse('${texto.replaceFirst(' ', 'T')}-03:00')?.toLocal();
}

String telefoneFormatado(String telefone) {
  final m = RegExp(r'^55(\d{2})(\d{4,5})(\d{4})$').firstMatch(telefone.replaceAll(RegExp(r'\D'), ''));
  return m == null ? telefone : '+55 (${m[1]}) ${m[2]}-${m[3]}';
}

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

String _texto(Object? v) => v == null ? '' : '$v';

Color? corHex(String hex) {
  final limpo = hex.replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(limpo)) {
    return null;
  }
  return Color(int.parse('FF$limpo', radix: 16));
}

class Escritorio {
  Escritorio({required this.nome, required this.url, required this.logo, required this.logoEscuro, this.corPrimaria, this.corSecundaria});

  factory Escritorio.deJson(Map<String, dynamic> j) => Escritorio(
    nome: _texto(j['nome']),
    url: _texto(j['url']),
    logo: _texto(j['logo']),
    logoEscuro: _texto(j['logo_escuro']),
    corPrimaria: corHex(_texto(j['cor_primaria'])),
    corSecundaria: corHex(_texto(j['cor_secundaria'])),
  );

  final String nome;
  final String url;
  final String logo;
  final String logoEscuro;
  final Color? corPrimaria;
  final Color? corSecundaria;
}

class Usuario {
  Usuario({
    required this.id,
    required this.nome,
    required this.apelido,
    required this.email,
    required this.admin,
    required this.avatar,
    required this.sac,
    this.site = false,
  });

  factory Usuario.deJson(Map<String, dynamic> j) {
    final areas = (j['areas'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Usuario(
      id: _int(j['id']),
      nome: _texto(j['nome']),
      apelido: _texto(j['apelido']),
      email: _texto(j['email']),
      admin: j['admin'] == true,
      avatar: j['avatar'] as String?,
      sac: areas['sac'] == true,
      site: areas['site'] == true,
    );
  }

  final int id;
  final String nome;
  final String apelido;
  final String email;
  final bool admin;
  final String? avatar;
  final bool sac;
  final bool site;

  String get exibicao => apelido.isNotEmpty ? apelido : nome;
}

class Perfil {
  Perfil({required this.usuario, required this.escritorio, required this.dispositivo, this.catalogo = false});

  factory Perfil.deJson(Map<String, dynamic> j) => Perfil(
    usuario: Usuario.deJson((j['usuario'] as Map).cast<String, dynamic>()),
    escritorio: Escritorio.deJson((j['escritorio'] as Map).cast<String, dynamic>()),
    dispositivo: j['dispositivo'] as String?,
    catalogo: (j['modulos'] as Map?)?['catalogo'] == true,
  );

  final Usuario usuario;
  final Escritorio escritorio;
  final String? dispositivo;
  final bool catalogo;
}

class VariacaoDoCatalogo {
  VariacaoDoCatalogo({required this.nome, required this.disponivel});

  factory VariacaoDoCatalogo.deJson(Map<String, dynamic> j) => VariacaoDoCatalogo(nome: _texto(j['nome']), disponivel: j['disponivel'] == true || _int(j['disponivel']) == 1);

  String nome;
  bool disponivel;

  Map<String, dynamic> paraJson() => {'nome': nome, 'disponivel': disponivel};
}

class ItemDoCatalogo {
  ItemDoCatalogo({
    required this.id,
    required this.nome,
    required this.codigo,
    required this.categoria,
    required this.descricao,
    required this.precoTexto,
    required this.precoCampo,
    required this.variacoes,
    required this.fotos,
    required this.fotosUrl,
    required this.disponivel,
  });

  factory ItemDoCatalogo.deJson(Map<String, dynamic> j) => ItemDoCatalogo(
    id: _int(j['id']),
    nome: _texto(j['nome']),
    codigo: _texto(j['codigo']),
    categoria: _texto(j['categoria']),
    descricao: _texto(j['descricao']),
    precoTexto: _texto(j['preco_texto']),
    precoCampo: _texto(j['preco_campo']),
    variacoes: (j['variacoes'] as List? ?? []).map((v) => VariacaoDoCatalogo.deJson((v as Map).cast<String, dynamic>())).toList(),
    fotos: (j['fotos'] as List? ?? []).map((f) => _texto(f).split('?').first).toList(),
    fotosUrl: (j['fotos_url'] as List? ?? []).map(_texto).toList(),
    disponivel: j['disponivel'] == true || _int(j['disponivel']) == 1,
  );

  final int id;
  final String nome;
  final String codigo;
  final String categoria;
  final String descricao;
  final String precoTexto;
  final String precoCampo;
  final List<VariacaoDoCatalogo> variacoes;
  final List<String> fotos;
  final List<String> fotosUrl;
  bool disponivel;

  String get textoDeBusca => [nome, codigo, categoria, descricao, ...variacoes.map((v) => v.nome)].join(' ').toLowerCase();
}

class Conversa {
  Conversa({
    required this.id,
    required this.interna,
    required this.status,
    required this.contatoNome,
    required this.telefone,
    required this.canal,
    required this.fotoUrl,
    required this.departamento,
    required this.atendenteNome,
    required this.naoLidas,
    required this.ultima,
    required this.ultimaEm,
    this.agendadasPendentes = 0,
  });

  factory Conversa.deJson(Map<String, dynamic> j) {
    final interna = _int(j['is_interno']) == 1 || j['is_interno'] == true;
    return Conversa(
      id: interna ? _int(j['contato_id']) : _int(j['id']),
      interna: interna,
      status: _texto(j['status']),
      contatoNome: _texto(j['contato_nome']).isNotEmpty ? _texto(j['contato_nome']) : _texto(j['telefone']),
      telefone: _texto(j['telefone']),
      canal: _texto(j['canal']).isNotEmpty ? _texto(j['canal']) : 'whatsapp',
      fotoUrl: _texto(j['foto_url']),
      departamento: _texto(j['departamento']),
      atendenteNome: _texto(j['atendente_nome']),
      naoLidas: _int(j['nao_lidas']),
      ultima: _texto(j['ultima']),
      ultimaEm: dataDoServidor(j['ultima_mensagem_em']),
      agendadasPendentes: _int(j['agendadas_pendentes']),
    );
  }

  final int id;
  final bool interna;
  final String status;
  final String contatoNome;
  final String telefone;
  final String canal;
  final String fotoUrl;
  final String departamento;
  final String atendenteNome;
  final int naoLidas;
  final String ultima;
  final DateTime? ultimaEm;
  final int agendadasPendentes;

  bool get encerrada => status == 'encerrada';
  bool get online => interna && status == 'online';
  bool get ausente => interna && status == 'ausente';
}

class ListaConversas {
  ListaConversas(this.conversas, this.temMais, this.filaTotal);

  final List<Conversa> conversas;
  final bool temMais;
  final int filaTotal;
}

class Mensagem {
  Mensagem({
    required this.id,
    required this.waMessageId,
    required this.direcao,
    required this.autor,
    required this.autorNome,
    required this.tipo,
    required this.conteudo,
    required this.midiaUrl,
    required this.midiaMime,
    required this.citaPrevia,
    required this.citaDe,
    required this.citaWaId,
    required this.transcricao,
    required this.interna,
    required this.apagada,
    required this.status,
    required this.criadoEm,
    this.reacao = '',
    this.editadaEm,
    this.textoOriginal,
    this.editadaPor,
    this.apagadaPor,
  });

  factory Mensagem.deJson(Map<String, dynamic> j) => Mensagem(
    id: _int(j['id']),
    waMessageId: _texto(j['wa_message_id']),
    direcao: _texto(j['direcao']),
    autor: _texto(j['autor']),
    autorNome: _texto(j['autor_nome']).isNotEmpty ? _texto(j['autor_nome']) : _texto(j['atendente_nome']),
    tipo: _texto(j['tipo']),
    conteudo: _texto(j['conteudo']),
    midiaUrl: _texto(j['midia_url']),
    midiaMime: _texto(j['midia_mime']),
    citaPrevia: _texto(j['cita_previa']),
    citaDe: _texto(j['cita_de']),
    citaWaId: _texto(j['cita_wa_id']),
    transcricao: _texto(j['transcricao']),
    interna: _int(j['interna']) == 1,
    apagada: j['apagada_em'] != null,
    status: _texto(j['status']),
    criadoEm: dataDoServidor(j['criado_em']),
    reacao: _texto(j['reacao']),
    editadaEm: dataDoServidor(j['editada_em']),
    textoOriginal: _texto(j['texto_original']).isNotEmpty ? _texto(j['texto_original']) : null,
    editadaPor: _texto(j['editada_por']).isNotEmpty ? _texto(j['editada_por']) : null,
    apagadaPor: _texto(j['apagada_por']).isNotEmpty ? _texto(j['apagada_por']) : null,
  );

  final int id;
  final String waMessageId;
  final String direcao;
  final String autor;
  final String autorNome;
  final String tipo;
  String conteudo;
  String midiaUrl;
  String midiaMime;
  final String citaPrevia;
  final String citaDe;
  final String citaWaId;
  String transcricao;
  final bool interna;
  bool apagada;
  String status;
  final DateTime? criadoEm;
  String reacao;
  DateTime? editadaEm;
  String? textoOriginal;
  String? editadaPor;
  String? apagadaPor;

  bool get editada => editadaEm != null;
  bool get enviada => direcao == 'saida';
  bool get evento => tipo == 'evento';

  String get resumo {
    if (conteudo.isNotEmpty) return conteudo;
    const rotulos = {'imagem': 'Imagem', 'audio': 'Áudio', 'video': 'Vídeo', 'documento': 'Documento', 'sticker': 'Figurinha'};
    return rotulos[tipo] ?? 'Mídia';
  }
}

class MensagemAgendada {
  MensagemAgendada({
    required this.id,
    required this.conversaId,
    required this.tipo,
    required this.conteudo,
    required this.midiaNome,
    required this.agendadoPara,
    required this.cancelarSeResponder,
    required this.autorNome,
  });

  factory MensagemAgendada.deJson(Map<String, dynamic> j) => MensagemAgendada(
    id: _int(j['id']),
    conversaId: _int(j['conversa_id']),
    tipo: _texto(j['tipo']).isNotEmpty ? _texto(j['tipo']) : 'texto',
    conteudo: _texto(j['conteudo']),
    midiaNome: _texto(j['midia_nome']),
    agendadoPara: dataDoServidor(j['agendado_para']),
    cancelarSeResponder: j['cancelar_se_responder'] == true || _int(j['cancelar_se_responder']) == 1,
    autorNome: _texto(j['autor_nome']).isNotEmpty ? _texto(j['autor_nome']) : 'Equipe',
  );

  final int id;
  final int conversaId;
  final String tipo;
  final String conteudo;
  final String midiaNome;
  final DateTime? agendadoPara;
  final bool cancelarSeResponder;
  final String autorNome;

  String get resumo {
    final mapa = {'imagem': 'Foto', 'video': 'Vídeo', 'audio': 'Áudio', 'documento': midiaNome.isNotEmpty ? midiaNome : 'Arquivo'};
    final tag = mapa[tipo] ?? '';
    final txt = conteudo.trim();
    if (tag.isNotEmpty && txt.isNotEmpty) return '[$tag] $txt';
    if (txt.isNotEmpty) return txt;
    return tag.isNotEmpty ? '[$tag]' : '';
  }
}

class DetalheConversa {
  DetalheConversa({
    required this.conversa,
    required this.mensagens,
    this.atualizacoes = const {},
    this.agendadas = const [],
    this.whatsappOficial = false,
    this.historico = const [],
  });

  factory DetalheConversa.deJson(Map<String, dynamic> j) => DetalheConversa(
    conversa: Conversa.deJson((j['conversa'] as Map).cast<String, dynamic>()),
    mensagens: (j['mensagens'] as List? ?? []).map((m) => Mensagem.deJson((m as Map).cast<String, dynamic>())).toList(),
    atualizacoes: {
      for (final chave in const ['recentesStatus', 'midiaRecente', 'reacoesRecentes', 'apagadasRecentes', 'transcricoesRecentes'])
        chave: (j[chave] as List? ?? []).whereType<Map>().map((m) => m.cast<String, dynamic>()).toList(),
    },
    agendadas: (j['agendadas'] as List? ?? []).whereType<Map>().map((m) => MensagemAgendada.deJson(m.cast<String, dynamic>())).toList(),
    whatsappOficial: j['whatsapp_oficial'] == true,
    historico: (j['historico'] as List? ?? []).whereType<Map>().map((m) => ItemDoHistorico.deJson(m.cast<String, dynamic>())).toList(),
  );

  final Conversa conversa;
  final List<Mensagem> mensagens;
  final Map<String, List<Map<String, dynamic>>> atualizacoes;
  final List<MensagemAgendada> agendadas;
  final bool whatsappOficial;
  final List<ItemDoHistorico> historico;

  bool aplicarEm(List<Mensagem> lista) {
    final porId = {for (final m in lista) m.id: m};
    final porWa = {for (final m in lista) if (m.waMessageId.isNotEmpty) m.waMessageId: m};
    var mudou = false;
    void trocar<T>(T atual, T novo, void Function(T) gravar) {
      if (atual != novo) {
        gravar(novo);
        mudou = true;
      }
    }

    for (final a in atualizacoes['recentesStatus'] ?? const <Map<String, dynamic>>[]) {
      final m = porWa[_texto(a['wa_message_id'])];
      if (m != null && _texto(a['status']).isNotEmpty) trocar(m.status, _texto(a['status']), (v) => m.status = v);
    }
    for (final a in atualizacoes['midiaRecente'] ?? const <Map<String, dynamic>>[]) {
      final m = porId[_int(a['id'])];
      if (m == null) continue;
      trocar(m.midiaUrl, _texto(a['midia_url']), (v) => m.midiaUrl = v);
      trocar(m.midiaMime, _texto(a['midia_mime']), (v) => m.midiaMime = v);
      if (_texto(a['status']).isNotEmpty) trocar(m.status, _texto(a['status']), (v) => m.status = v);
    }
    for (final a in atualizacoes['reacoesRecentes'] ?? const <Map<String, dynamic>>[]) {
      final m = porId[_int(a['id'])];
      if (m != null) trocar(m.reacao, _texto(a['reacao']), (v) => m.reacao = v);
    }
    for (final a in atualizacoes['apagadasRecentes'] ?? const <Map<String, dynamic>>[]) {
      final m = porId[_int(a['id'])];
      if (m != null) trocar(m.apagada, true, (v) => m.apagada = v);
    }
    for (final a in atualizacoes['transcricoesRecentes'] ?? const <Map<String, dynamic>>[]) {
      final m = porId[_int(a['id'])];
      if (m != null && _texto(a['transcricao']).isNotEmpty) trocar(m.transcricao, _texto(a['transcricao']), (v) => m.transcricao = v);
    }
    return mudou;
  }
}

class Opcao {
  Opcao({required this.id, required this.nome});

  factory Opcao.deJson(Map<String, dynamic> j) => Opcao(id: _int(j['id']), nome: _texto(j['nome']));

  final int id;
  final String nome;
}

class RespostaRapida {
  RespostaRapida({required this.titulo, required this.atalho, required this.conteudo});

  factory RespostaRapida.deJson(Map<String, dynamic> j) =>
      RespostaRapida(titulo: _texto(j['titulo']), atalho: _texto(j['atalho']), conteudo: _texto(j['conteudo']));

  final String titulo;
  final String atalho;
  final String conteudo;

  bool combina(String termo) => '$titulo $atalho $conteudo'.toLowerCase().contains(termo.toLowerCase());
}

class Notificacao {
  Notificacao({
    required this.tipo,
    required this.titulo,
    required this.sub,
    required this.quando,
    required this.atrasada,
    required this.conversaId,
    required this.colegaId,
  });

  factory Notificacao.deJson(Map<String, dynamic> j) {
    final alvo = Uri.tryParse(_texto(j['url']))?.queryParameters['c'] ?? '';
    return Notificacao(
      tipo: _texto(j['tipo']),
      titulo: _texto(j['titulo']),
      sub: _texto(j['sub']),
      quando: dataDoServidor(j['quando']),
      atrasada: j['atrasada'] == true,
      conversaId: alvo.startsWith('int_') ? null : int.tryParse(alvo),
      colegaId: alvo.startsWith('int_') ? int.tryParse(alvo.substring(4)) : null,
    );
  }

  final String tipo;
  final String titulo;
  final String sub;
  final DateTime? quando;
  final bool atrasada;
  final int? conversaId;
  final int? colegaId;
}

DateTime? horarioDaAgenda(Object? valor) => DateTime.tryParse(_texto(valor).replaceFirst(' ', 'T'));

class OpcaoAgenda {
  OpcaoAgenda({required this.id, required this.nome, this.duracaoMin = 0});

  factory OpcaoAgenda.deJson(Map<String, dynamic> j) => OpcaoAgenda(id: _int(j['id']), nome: _texto(j['nome']), duracaoMin: _int(j['duracao_min']));

  final int id;
  final String nome;
  final int duracaoMin;
}

class Agendamento {
  Agendamento({
    required this.id,
    required this.contatoId,
    required this.conversaId,
    required this.contato,
    required this.telefone,
    required this.servicos,
    required this.servicoIds,
    required this.profissionalId,
    required this.profissional,
    required this.responsavelIds,
    required this.responsaveis,
    required this.inicio,
    required this.fim,
    required this.local,
    required this.observacoes,
    required this.situacao,
    required this.situacaoNome,
    required this.origem,
    required this.serieId,
    required this.serie,
  });

  factory Agendamento.deJson(Map<String, dynamic> j) => Agendamento(
    id: _int(j['id']),
    contatoId: _int(j['contato_id']),
    conversaId: _int(j['conversa_id']),
    contato: _texto(j['contato']),
    telefone: _texto(j['telefone']),
    servicos: _texto(j['servicos']),
    servicoIds: [for (final s in (j['servico_ids'] as List? ?? const [])) _int(s)],
    profissionalId: _int(j['profissional_id']),
    profissional: _texto(j['profissional']),
    responsavelIds: [for (final r in (j['responsavel_ids'] as List? ?? const [])) _int(r)],
    responsaveis: _texto(j['responsaveis']).isNotEmpty ? _texto(j['responsaveis']) : _texto(j['profissional']),
    inicio: horarioDaAgenda(j['inicio']) ?? DateTime.now(),
    fim: horarioDaAgenda(j['fim']) ?? DateTime.now(),
    local: _texto(j['local']),
    observacoes: _texto(j['observacoes']),
    situacao: _texto(j['situacao']),
    situacaoNome: _texto(j['situacao_nome']),
    origem: _texto(j['origem']),
    serieId: _int(j['serie_id']),
    serie: _texto(j['serie']),
  );

  final int id;
  final int contatoId;
  final int conversaId;
  final String contato;
  final String telefone;
  final String servicos;
  final List<int> servicoIds;
  final int profissionalId;
  final String profissional;
  final List<int> responsavelIds;
  final String responsaveis;
  final DateTime inicio;
  final DateTime fim;
  final String local;
  final String observacoes;
  final String situacao;
  final String situacaoNome;
  final String origem;
  final int serieId;
  final String serie;

  bool get naSerie => serieId > 0;
  bool get preReserva => situacao == 'pre_reserva';
  bool get encerrado => situacao == 'cancelado' || situacao == 'faltou';
}

class Bloqueio {
  Bloqueio({required this.titulo, required this.inicio, required this.fim, required this.responsavel});

  factory Bloqueio.deJson(Map<String, dynamic> j) {
    final dia = _texto(j['data']);
    return Bloqueio(
      titulo: _texto(j['titulo']),
      inicio: DateTime.tryParse('${dia}T${_texto(j['inicio'])}') ?? DateTime.now(),
      fim: DateTime.tryParse('${dia}T${_texto(j['fim'])}') ?? DateTime.now(),
      responsavel: _texto(j['profissional_nome']),
    );
  }

  final String titulo;
  final DateTime inicio;
  final DateTime fim;
  final String responsavel;
}

class PreReserva {
  PreReserva({required this.id, required this.inicio, required this.contato, required this.servicos});

  factory PreReserva.deJson(Map<String, dynamic> j) => PreReserva(
    id: _int(j['id']),
    inicio: horarioDaAgenda(j['inicio']) ?? DateTime.now(),
    contato: _texto(j['contato']),
    servicos: _texto(j['servicos']),
  );

  final int id;
  final DateTime inicio;
  final String contato;
  final String servicos;
}

class DadosDaAgenda {
  DadosDaAgenda({
    required this.agendamentos,
    required this.bloqueios,
    required this.preReservas,
    required this.servicos,
    required this.profissionais,
    required this.responsaveis,
    required this.situacoes,
    required this.repeticoes,
  });

  factory DadosDaAgenda.deJson(Map<String, dynamic> j) {
    Map<String, String> mapa(Object? v) => v is Map ? {for (final e in v.entries) '${e.key}': _texto(e.value)} : const {};
    List<Map<String, dynamic>> lista(Object? v) => [for (final i in (v as List? ?? const [])) if (i is Map<String, dynamic>) i];
    return DadosDaAgenda(
      agendamentos: [for (final a in lista(j['agendamentos'])) Agendamento.deJson(a)],
      bloqueios: [for (final b in lista(j['indisponiveis'])) Bloqueio.deJson(b)],
      preReservas: [for (final p in lista(j['pre_reservas'])) PreReserva.deJson(p)],
      servicos: [for (final s in lista(j['servicos'])) OpcaoAgenda.deJson(s)],
      profissionais: [for (final p in lista(j['profissionais'])) OpcaoAgenda.deJson(p)],
      responsaveis: [for (final p in lista(j['responsaveis'])) OpcaoAgenda.deJson(p)],
      situacoes: mapa(j['situacoes']),
      repeticoes: mapa(j['repeticoes']),
    );
  }

  final List<Agendamento> agendamentos;
  final List<Bloqueio> bloqueios;
  final List<PreReserva> preReservas;
  final List<OpcaoAgenda> servicos;
  final List<OpcaoAgenda> profissionais;
  final List<OpcaoAgenda> responsaveis;
  final Map<String, String> situacoes;
  final Map<String, String> repeticoes;
}

class ContatoDaAgenda {
  ContatoDaAgenda({required this.contatoId, required this.conversaId, required this.nome, required this.telefone});

  factory ContatoDaAgenda.deJson(Map<String, dynamic> j) => ContatoDaAgenda(
    contatoId: _int(j['contato_id']),
    conversaId: _int(j['conversa_id']),
    nome: _texto(j['nome']),
    telefone: _texto(j['telefone']),
  );

  final int contatoId;
  final int conversaId;
  final String nome;
  final String telefone;
}

class ItemDoHistorico {
  ItemDoHistorico({required this.entrada, required this.tipo, required this.conteudo, required this.criadoEm});

  factory ItemDoHistorico.deJson(Map<String, dynamic> j) => ItemDoHistorico(
    entrada: _texto(j['direcao']) != 'saida',
    tipo: _texto(j['tipo']),
    conteudo: _texto(j['conteudo']),
    criadoEm: dataDoServidor(j['criado_em']),
  );

  final bool entrada;
  final String tipo;
  final String conteudo;
  final DateTime? criadoEm;
}

class Lugar {
  const Lugar({required this.nome, required this.endereco, required this.latitude, required this.longitude});

  factory Lugar.deJson(Map<String, dynamic> j) => Lugar(
    nome: _texto(j['nome']),
    endereco: _texto(j['endereco']),
    latitude: (j['latitude'] as num?)?.toDouble() ?? double.tryParse(_texto(j['latitude'])) ?? 0,
    longitude: (j['longitude'] as num?)?.toDouble() ?? double.tryParse(_texto(j['longitude'])) ?? 0,
  );

  final String nome;
  final String endereco;
  final double latitude;
  final double longitude;

  Map<String, String> paraEnviar() => {
    'nome': nome,
    'endereco': endereco,
    'latitude': latitude.toStringAsFixed(7),
    'longitude': longitude.toStringAsFixed(7),
  };
}

class ContatoParaCartao {
  const ContatoParaCartao({required this.nome, required this.telefone});

  factory ContatoParaCartao.deJson(Map<String, dynamic> j) => ContatoParaCartao(nome: _texto(j['nome']), telefone: _texto(j['telefone']));

  final String nome;
  final String telefone;
}
