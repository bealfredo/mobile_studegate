import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:mobile_studegate/screeens/situacao_academica/upload_foto_screen.dart';
import 'package:mobile_studegate/models/curso.dart';
import 'package:mobile_studegate/models/aluno.dart';
import 'package:mobile_studegate/main.dart';
import 'package:mobile_studegate/services/aluno_service.dart';
import 'package:mobile_studegate/screeens/rematricula_online/rematricula_edit_aluno_screen.dart';
// import 'package:mobile_studegate/views/upload_imagem_aluno.dart'; // Certifique-se que esse caminho está correto

class SituacaoAcademicaViewScreen extends StatefulWidget {
  final Curso curso;
  final bool showBack;

  const SituacaoAcademicaViewScreen({super.key, required this.curso, this.showBack = true});

  @override
  State<SituacaoAcademicaViewScreen> createState() => _SituacaoAcademicaViewScreenState();
}

class _SituacaoAcademicaViewScreenState extends State<SituacaoAcademicaViewScreen> {
  Aluno? _aluno;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchAluno();
  }

  Future<void> _fetchAluno() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await getAlunoByToken();
      if (resp.statusCode >= 200 && resp.statusCode < 300 && resp.body.isNotEmpty) {
        final data = jsonDecode(utf8.decode(resp.bodyBytes));
        setState(() {
          _aluno = Aluno.fromJson(data);
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
          _error = 'Falha ao carregar dados (${resp.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Erro de conexão';
      });
    }
  }

  List<Widget> _buildDocumentoCards() {
    final user = _aluno;
    if (user == null) return [];

    bool _has(String? v) => (v ?? '').trim().isNotEmpty;
    final enderecoOk = _has(user.cep) && _has(user.logradouro) && _has(user.numero) && _has(user.cidade) && _has(user.uf) && _has(user.bairro);

    String _fmtDate(DateTime? dt) {
      if (dt == null) return '';
      final d = dt.toLocal();
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(d.day)}/${two(d.month)}/${d.year}';
    }

    String _addr() {
      final parts = <String>[];
      if (_has(user.logradouro)) {
        final numero = _has(user.numero) ? ', ${user.numero}' : '';
        parts.add('${user.logradouro}$numero');
      }
      final bairroCidade = [];
      if (_has(user.bairro)) bairroCidade.add(user.bairro);
      if (_has(user.cidade)) bairroCidade.add(user.cidade);
      String uf = _has(user.uf) ? user.uf! : '';
      String bc = bairroCidade.join(' - ');
      if (bc.isNotEmpty && uf.isNotEmpty) bc = '$bc/$uf';
      if (bc.isNotEmpty) parts.add(bc);
      if (_has(user.cep)) parts.add('CEP: ${user.cep}');
      return parts.join(' • ');
    }

    return [
      DocumentoCard(titulo: "Foto", entregue: _has(user.imagemPrincipal), valor: user.imagemPrincipal),
      DocumentoCard(titulo: "CPF (CIC)", entregue: _has(user.cpf), valor: user.cpf),
      DocumentoCard(titulo: "Email Pessoal", entregue: _has(user.emailPessoal), valor: user.emailPessoal ?? ''),
      DocumentoCard(titulo: "Telefone Celular Principal", entregue: _has(user.telefoneCelular1), valor: user.telefoneCelular1 ?? ''),
      DocumentoCard(titulo: "Telefone Celular (Alternativo)", entregue: _has(user.telefoneCelular2), valor: user.telefoneCelular2 ?? ''),
      DocumentoCard(titulo: "Telefone Fixo", entregue: _has(user.telefoneFixo), valor: user.telefoneFixo ?? ''),
      DocumentoCard(titulo: "Endereço (CEP, Logradouro, Nº, Cidade, UF, Bairro)", entregue: enderecoOk, valor: _addr()),
      DocumentoCard(titulo: "Cor/Raça", entregue: _has(user.corRaca), valor: user.corRaca ?? ''),
      DocumentoCard(titulo: "Data de Nascimento", entregue: user.dataNascimento != null, valor: _fmtDate(user.dataNascimento)),
    ];
  }

  @override
  Widget build(BuildContext context) {
  final user = _aluno;

  final userImage =
    '$baseUrlApi/alunos/${user?.id}/download/imagem/${user?.imagemPrincipal}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        automaticallyImplyLeading: widget.showBack,
        leading: widget.showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          'MEU PERFIL',
          style: const TextStyle(color: fontColor),
        ),
      ),
    body: _loading && user == null
      ? const Center(child: CircularProgressIndicator())
      : _error != null && user == null
        ? Center(child: Text(_error!))
        : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UploadFotoScreen(),
                      ),
                    ).then((result) {
                      if (result == true) {
                        setState(() {}); // Atualiza imagem
                      }
                    });
                  },
                  child: Stack(
                    children: [
                      ClipOval(
                        child: Image.network(
                          userImage,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey[600],
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.blue[800],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${user?.nome ?? ''} ${user?.sobrenome ?? ''}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user?.login ?? '',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditarAlunoScreen(),
                            ),
                          ).then((ok) async {
                            if (ok == true) {
                              await _fetchAluno();
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: fontColor,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'ATUALIZAR DADOS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Dados do usuário',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _fetchAluno();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: _buildDocumentoCards(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildInfo(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title = ",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class DocumentoCard extends StatelessWidget {
  final String titulo;
  final bool entregue;
  final String? valor;

  const DocumentoCard({
    Key? key,
    required this.titulo,
    required this.entregue,
    this.valor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color statusColor = entregue ? Colors.green : Colors.red;
    final String statusText = entregue ? "Entregue" : "Pendente";
  // Removed obrigatorio label

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: entregue ? Colors.green[50] : Colors.red[50],
                border: Border.all(color: statusColor, width: 2),
              ),
              child: Icon(
                entregue ? Icons.check : Icons.close,
                color: statusColor,
                size: 16,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  // no obrigatorio label
                  if (valor != null && valor!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      valor!,
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
