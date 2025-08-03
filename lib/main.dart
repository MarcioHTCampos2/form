import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formulário Cadastro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CadastroForm(),
    );
  }
}

class CadastroForm extends StatefulWidget {
  const CadastroForm({super.key});

  @override
  State<CadastroForm> createState() => _CadastroFormState();
}

class _CadastroFormState extends State<CadastroForm> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  DateTime? _dataNascimento;
  String? _sexo;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dataNascimento) {
      setState(() {
        _dataNascimento = picked;
      });
    }
  }

  bool _isMaiorDeIdade() {
    if (_dataNascimento == null) return false;
    final hoje = DateTime.now();
    final idade = hoje.year - _dataNascimento!.year;
    if (hoje.month < _dataNascimento!.month ||
        (hoje.month == _dataNascimento!.month && hoje.day < _dataNascimento!.day)) {
      return idade - 1 >= 18;
    }
    return idade >= 18;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_isMaiorDeIdade()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Você deve ter mais de 18 anos para se cadastrar')),
        );
        return;
      }

      // Processar dados do formulário
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cadastro realizado: ${_nomeController.text}')),
      );
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulário de Cadastro'),
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9, // 90% da largura da tela
          constraints: const BoxConstraints(maxWidth: 500), // Máximo de 500px de largura
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min, // Faz a coluna ocupar apenas o espaço necessário
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome Completo',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira seu nome completo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Data de Nascimento',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dataNascimento == null
                              ? 'Selecione uma data'
                              : '${_dataNascimento!.day}/${_dataNascimento!.month}/${_dataNascimento!.year}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Sexo',
                    border: OutlineInputBorder(),
                  ),
                  value: _sexo,
                  items: const [
                    DropdownMenuItem(
                      value: 'Homem',
                      child: Text('Homem'),
                    ),
                    DropdownMenuItem(
                      value: 'Mulher',
                      child: Text('Mulher'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _sexo = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Por favor, selecione seu sexo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text('Cadastrar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}