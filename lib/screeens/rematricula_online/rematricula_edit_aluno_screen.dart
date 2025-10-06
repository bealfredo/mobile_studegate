import 'package:flutter/material.dart';
import 'package:mobile_studegate/main.dart';
import 'package:mobile_studegate/providers/auth_provider.dart';
import 'package:mobile_studegate/services/usuario_service.dart';
import 'package:provider/provider.dart';

class EditarUsuarioScreen extends StatefulWidget {
  const EditarUsuarioScreen({Key? key}) : super(key: key);

  @override
  _EditarUsuarioScreenState createState() => _EditarUsuarioScreenState();
}

class _EditarUsuarioScreenState extends State<EditarUsuarioScreen> {
  
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _corRacaController;
  late TextEditingController _ufController;
  late TextEditingController _cidadeController;
  late TextEditingController _bairroController;
  late TextEditingController _cepController;
  late TextEditingController _logradouroController;
  late TextEditingController _numeroController;
  late TextEditingController _complementoController;
  late TextEditingController _emailPessoalController;
  late TextEditingController _telefoneCelular1Controller;
  late TextEditingController _telefoneCelular2Controller;
  late TextEditingController _telefoneFixoController;
  bool _isLoading = false;

  // Cores para estilização
  final Color _fieldBgColor = Colors.grey[100]!;
  final Color _fieldBorderColor = Colors.grey[300]!;
  final TextStyle _labelStyle = TextStyle(
    color: Colors.blue[800], 
    fontWeight: FontWeight.w500
  );
  
  @override
  void initState() {
    super.initState();
    // Inicializa os controllers
    _corRacaController = TextEditingController();
    _ufController = TextEditingController();
    _cidadeController = TextEditingController();
    _bairroController = TextEditingController();
    _cepController = TextEditingController();
    _logradouroController = TextEditingController();
    _numeroController = TextEditingController();
    _complementoController = TextEditingController();
    _emailPessoalController = TextEditingController();
    _telefoneCelular1Controller = TextEditingController();
    _telefoneCelular2Controller = TextEditingController();
    _telefoneFixoController = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Força atualização dos dados do usuário via token antes de preencher os campos
      try {
        await Provider.of<AuthProvider>(context, listen: false).checkLoginStatus();
      } catch (_) {}
      _carregarDadosDoUsuario();
    });
  }

  void _carregarDadosDoUsuario() {
    final usuario = Provider.of<AuthProvider>(context, listen: false).user;
    print('Carregando dados do usuário: ${usuario?.id}');
    if (usuario != null) {
      _corRacaController.text = usuario.corRaca ?? '';
      _ufController.text = usuario.uf ?? '';
      _cidadeController.text = usuario.cidade ?? '';
      _bairroController.text = usuario.bairro ?? '';
      _cepController.text = usuario.cep ?? '';
      _logradouroController.text = usuario.logradouro ?? '';
      _numeroController.text = usuario.numero ?? '';
      _complementoController.text = usuario.complemento ?? '';
      _emailPessoalController.text = usuario.emailPessoal ?? '';
      _telefoneCelular1Controller.text = usuario.telefoneCelular1 ?? '';
      _telefoneCelular2Controller.text = usuario.telefoneCelular2 ?? '';
      _telefoneFixoController.text = usuario.telefoneFixo ?? '';
    }
  }

  @override
  void dispose() {
    _corRacaController.dispose();
    _ufController.dispose();
    _cidadeController.dispose();
    _bairroController.dispose();
    _cepController.dispose();
    _logradouroController.dispose();
    _numeroController.dispose();
    _complementoController.dispose();
    _emailPessoalController.dispose();
    _telefoneCelular1Controller.dispose();
    _telefoneCelular2Controller.dispose();
    _telefoneFixoController.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final usuario = Provider.of<AuthProvider>(context, listen: false).user;
      if (usuario == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuário não encontrado'))
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Preparar os dados para atualização (somente campos preenchidos)
      Map<String, dynamic> dadosAtualizados = {};
      void putIfNotEmpty(String key, String value) {
        if (value.trim().isNotEmpty) dadosAtualizados[key] = value.trim();
      }
      putIfNotEmpty("corRaca", _corRacaController.text);
      putIfNotEmpty("uf", _ufController.text);
      putIfNotEmpty("cidade", _cidadeController.text);
      putIfNotEmpty("bairro", _bairroController.text);
      putIfNotEmpty("cep", _cepController.text);
      putIfNotEmpty("logradouro", _logradouroController.text);
      putIfNotEmpty("numero", _numeroController.text);
      putIfNotEmpty("complemento", _complementoController.text);
      putIfNotEmpty("emailPessoal", _emailPessoalController.text);
      putIfNotEmpty("telefoneCelular1", _telefoneCelular1Controller.text);
      putIfNotEmpty("telefoneCelular2", _telefoneCelular2Controller.text);
      putIfNotEmpty("telefoneFixo", _telefoneFixoController.text);

      try {
  final response = await updateUsuario(dadosAtualizados);
        
        setState(() {
          _isLoading = false;
        });

        if (response.statusCode == 200 || response.statusCode == 204) {
          // Recarrega dados do usuário via token e volta para a página de perfil
          try {
            await Provider.of<AuthProvider>(context, listen: false).checkLoginStatus();
          } catch (_) {}
          if (!mounted) return;
          Navigator.pop(context, true);
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao atualizar: ${response.statusCode} - ${response.body}'))
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro de conexão: $e'))
        );
      }
    }
  }

  // Método para criar um campo de texto com estilo e validação
  Widget _buildTextField({
    required TextEditingController controller, 
    required String label, 
    String? hintText,
    TextInputType? keyboardType,
    String? Function(String?)? customValidator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _labelStyle,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _fieldBgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _fieldBorderColor),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[400]),
            ),
            validator: customValidator ?? (value) {
              // Campos não são obrigatórios por padrão; só validamos se customValidator informar
              return null;
            },
          ),
        ),
      ],
    );
  }

  // Método para criar uma seção com título
  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.blue[800]!, width: 2),
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...children,
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DADOS PESSOAIS',
          style: TextStyle(color: fontColor),
        ),
        backgroundColor: primaryColor,
        // leading: IconButton(
        //   icon: Icon(Icons.arrow_back, color: fontColor),
        //   onPressed: () {
        //     // Navigator.pop(context, false);
        //   },
        // ),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final usuario = authProvider.user;
          
          if (usuario == null) {
            return const Center(child: Text('Usuário não encontrado'));
          }
          
          return _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Seção de informações pessoais
                    _buildSection('Informações Pessoais', [
                      // Row com imagem e dados pessoais
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Imagem do usuario
                          // Container(
                          //   width: 100,
                          //   height: 100,
                          //   decoration: BoxDecoration(
                          //     borderRadius: BorderRadius.circular(10),
                          //     border: Border.all(color: Colors.grey[300]!),
                          //     image: DecorationImage(
                          //       image: usuario.imagemPrincipal.isNotEmpty
                          //           ? NetworkImage(usuario.imagemPrincipal) as ImageProvider
                          //           : const AssetImage('assets/images/profile_placeholder.png'),
                          //       fit: BoxFit.cover,
                          //     ),
                          //   ),
                          // ),
                          // const SizedBox(width: 16),
                          
                          // Informações do perfil (não editáveis)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${usuario.nome} ${usuario.sobrenome}',
                                  style: const TextStyle(
                                    fontSize: 18, 
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Matrícula: ${usuario.matricula}'),
                                const SizedBox(height: 4),
                                Text('CPF: ${usuario.cpf}'),
                                const SizedBox(height: 4),
                                Text('Login: ${usuario.login}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Campo Cor/Raça
                      _buildTextField(
                        controller: _corRacaController,
                        label: 'Cor/Raça',
                        hintText: 'Ex: Branca, Preta, Parda, Amarela, Indígena',
                      ),
                    ]),
                    
                    // Seção de Endereço
                    _buildSection('Endereço', [
                      // CEP e UF
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              controller: _cepController, 
                              label: 'CEP',
                              hintText: 'Ex: 00000-000',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 1,
                            child: _buildTextField(
                              controller: _ufController, 
                              label: 'UF',
                              hintText: 'Ex: SP',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Cidade e Bairro
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _cidadeController, 
                              label: 'Cidade',
                              hintText: 'Ex: São Paulo',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              controller: _bairroController, 
                              label: 'Bairro',
                              hintText: 'Ex: Centro',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Logradouro
                      _buildTextField(
                        controller: _logradouroController, 
                        label: 'Logradouro',
                        hintText: 'Ex: Av. Paulista',
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Número e Complemento
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildTextField(
                              controller: _numeroController, 
                              label: 'Número',
                              hintText: 'Ex: 1500',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              controller: _complementoController, 
                              label: 'Complemento',
                              hintText: 'Ex: Apto 42, Bloco B',
                            ),
                          ),
                        ],
                      ),
                    ]),
                    
                    // Seção de Contatos
                    _buildSection('Informações de Contato', [
                      // Email
                      _buildTextField(
                        controller: _emailPessoalController, 
                        label: 'Email Pessoal',
                        hintText: 'Ex: meuemail@exemplo.com',
                        keyboardType: TextInputType.emailAddress,
                        customValidator: (value) {
                          // Email é opcional; se preenchido, valida formato
                          if (value != null && value.isNotEmpty) {
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Informe um email válido';
                            }
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Telefone Celular 1
                      _buildTextField(
                        controller: _telefoneCelular1Controller, 
                        label: 'Telefone Celular Principal',
                        hintText: 'Ex: (00) 00000-0000',
                        keyboardType: TextInputType.phone,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Telefone Celular 2
                      _buildTextField(
                        controller: _telefoneCelular2Controller, 
                        label: 'Telefone Celular (Alternativo)',
                        hintText: 'Ex: (00) 00000-0000',
                        keyboardType: TextInputType.phone,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Telefone Fixo
                      _buildTextField(
                        controller: _telefoneFixoController, 
                        label: 'Telefone Fixo',
                        hintText: 'Ex: (00) 0000-0000',
                        keyboardType: TextInputType.phone,
                      ),
                    ]),
                    
                    const SizedBox(height: 32),
                    
                    // Botão Salvar
                    ElevatedButton(
                      onPressed: _isLoading ? null : salvar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: fontColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'SALVAR ALTERAÇÕES',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
        },
      ),
    );
  }
}