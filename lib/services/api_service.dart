import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/character.dart';

/// Wyjątek rzucany przy problemach z komunikacją z API.
/// Niesie czytelny dla użytkownika komunikat.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Serwis odpowiedzialny za komunikację z Rick and Morty REST API.
///
/// Realizuje dwa różne zapytania REST:
///  1. pobranie listy postaci (z paginacją),
///  2. pobranie szczegółów pojedynczej postaci.
class ApiService {
  static const String _baseUrl = 'https://rickandmortyapi.com/api';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Zapytanie REST #1 — pobranie listy postaci dla danej strony.
  /// Zwraca listę obiektów [Character].
  Future<List<Character>> fetchCharacters({int page = 1}) async {
    final uri = Uri.parse('$_baseUrl/character?page=$page');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data['results'] as List<dynamic>;
        return results
            .map((e) => Character.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 404) {
        // Brak kolejnych stron — zwracamy pustą listę.
        return [];
      } else {
        throw ApiException(
          'Serwer zwrócił błąd (kod ${response.statusCode}). Spróbuj ponownie później.',
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      // Brak internetu, timeout, błąd parsowania itp.
      throw ApiException(
        'Nie udało się pobrać danych z serwera. Sprawdź połączenie z internetem.',
      );
    }
  }

  /// Zapytanie REST #2 — pobranie szczegółów pojedynczej postaci po jej id.
  Future<Character> fetchCharacterById(int id) async {
    final uri = Uri.parse('$_baseUrl/character/$id');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Character.fromJson(data);
      } else {
        throw ApiException(
          'Nie udało się pobrać szczegółów postaci (kod ${response.statusCode}).',
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Nie udało się pobrać szczegółów. Sprawdź połączenie z internetem.',
      );
    }
  }

  void dispose() => _client.close();
}
