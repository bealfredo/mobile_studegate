import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_studegate/main.dart';
import 'package:hive_flutter/hive_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:http_parser/http_parser.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as path;


// Future<dynamic> getMedias() async {
//   var url = Uri.parse('$baseUrlApi/media');

//   var response = await http.get(url);

//   if (response.statusCode == 200) {
//     var data = json.decode(utf8.decode(response.bodyBytes));
//     List<Media> medias = (data as List).map((item) => Media.fromJson(item)).toList();
//     return medias;
//   } else {
//     print("Erro ao fazer a requisição: ${response.statusCode}");
//     return [];
//   }
// }

// Future<http.Response> postMedia(Map<String, dynamic> media) async {
//   var url = Uri.parse('$baseUrlApi/media');
//   var response = await http.post(
//     url,
//     body: json.encode(media),
//     headers: {'Content-Type': 'application/json'},
//   );
//   return response;
// }

// Future<http.Response> deleteMedia(String id) async {
//   var url = Uri.parse('$baseUrlApi/media/$id');
//   var response = await http.delete(url);
//   return response;
// }

// Future<http.Response> updateMedia(String id, Map<String, dynamic> media) async {
//   var url = Uri.parse('$baseUrlApi/media/$id');
//   var response = await http.put(
//     url,
//     body: json.encode(media),
//     headers: {'Content-Type': 'application/json'},
//   );
//   return response;
// }

Future<http.Response> loginStudent(String login, String senha) async {
  final url = Uri.parse('$baseUrlApi/auth');
  
  // Corpo da requisição conforme o formato mostrado no curl
  final requestBody = jsonEncode({
    'login': login,
    'senha': senha,
    'idTipoPerfil': 5  // Valor fixo para perfil de aluno
  });

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': '*/*',
      },
      body: requestBody,
    );

    return response;
  } catch (e) {
    // Repassando a exceção para ser tratada no AuthProvider
    rethrow;
  }
}

// Atualiza dados do próprio aluno (self-update) conforme o endpoint de PATCH /alunos/selfupdate
Future<http.Response> updateAluno(Map<String, dynamic> alunoContato) async {

  final url = Uri.parse('$baseUrlApi/alunos/selfupdate');

  // Recupera token salvo no Hive (se existir)
  String? token;
  try {
    final box = await Hive.openBox('auth_box');
    token = box.get('auth_token');
  } catch (_) {}

  final headers = <String, String>{
    'Content-Type': 'application/json',
    'accept': '*/*',
  };
  if (token != null && token.isNotEmpty) {
    headers['Authorization'] = token.startsWith('Bearer ')
        ? token
        : 'Bearer $token';
  }

  final response = await http.patch(
    url,
    headers: headers,
  body: jsonEncode(alunoContato),
  );

  return response;

}


Future<http.Response> uploadImagemAluno(String userId, XFile imagem) async {
  final uri = Uri.parse('$baseUrlApi/alunos/$userId/upload/imagem');

  var request = http.MultipartRequest('PATCH', uri); // Corrigido de POST para PATCH

  // Anexa token se existir
  try {
    final box = await Hive.openBox('auth_box');
    final token = box.get('auth_token');
    if (token != null && (token as String).isNotEmpty) {
      request.headers['Authorization'] = (token as String).startsWith('Bearer ')
          ? token
          : 'Bearer $token';
    }
  } catch (_) {}

  if (kIsWeb) {
    // Web: lê os bytes do arquivo e envia como multipart com nome do campo "imagem"
    var byteData = await imagem.readAsBytes();
    var multipartFile = http.MultipartFile.fromBytes(
      'imagem', // nome do campo conforme Swagger
      byteData,
      filename: imagem.name,
      contentType: MediaType('image', 'png'), // ajuste o tipo se necessário
    );
    request.files.add(multipartFile);
  } else {
    // Android/iOS: usa fromPath com nome do campo correto
    var multipartFile = await http.MultipartFile.fromPath(
      'imagem', // nome do campo conforme Swagger
      imagem.path,
      filename: imagem.name,
    );
    request.files.add(multipartFile);
  }

  final streamedResponse = await request.send();
  return http.Response.fromStream(streamedResponse);
}

/// Recupera as informações do usuário autenticado usando o token salvo
Future<http.Response> getAlunoByToken() async {
  final url = Uri.parse('$baseUrlApi/alunos/findbytoken');

  // Recupera token salvo no Hive (se existir)
  String? token;
  try {
    final box = await Hive.openBox('auth_box');
    token = box.get('auth_token');
  } catch (_) {}

  final headers = <String, String>{
    'accept': '*/*',
  };
  if (token != null && token.isNotEmpty) {
    headers['Authorization'] = token.startsWith('Bearer ')
        ? token
        : 'Bearer $token';
  }

  final response = await http.get(url, headers: headers);
  return response;
}
