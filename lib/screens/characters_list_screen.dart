import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../widgets/character_card.dart';
import '../widgets/error_view.dart';
import 'character_detail_screen.dart';

/// Ekran listy postaci (ekran główny aplikacji).
///
/// Obsługuje:
///  - stan ładowania danych,
///  - błędy z czytelnym komunikatem,
///  - tryb offline (dane z lokalnej bazy SQLite),
///  - paginację (doładowywanie kolejnych stron).
class CharactersListScreen extends StatefulWidget {
  const CharactersListScreen({super.key});

  @override
  State<CharactersListScreen> createState() => _CharactersListScreenState();
}

class _CharactersListScreenState extends State<CharactersListScreen> {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService.instance;
  final ScrollController _scrollController = ScrollController();

  final List<Character> _characters = [];
  bool _isLoading = true; // ładowanie pierwszej strony
  bool _isLoadingMore = false; // doładowywanie kolejnych stron
  bool _isOffline = false; // czy dane pochodzą z cache
  String? _errorMessage;
  int _page = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore &&
        !_isOffline) {
      _loadMore();
    }
  }

  /// Ładowanie pierwszej strony: próba z API, w razie błędu — cache.
  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isOffline = false;
    });

    try {
      final data = await _apiService.fetchCharacters(page: 1);
      // Sukces — zapisujemy do lokalnej bazy (cache) i pokazujemy dane.
      await _dbService.cacheCharacters(data);
      setState(() {
        _characters
          ..clear()
          ..addAll(data);
        _page = 1;
        _hasMore = data.isNotEmpty;
        _isLoading = false;
        _isOffline = false;
      });
    } on ApiException catch (e) {
      // Błąd sieci — próbujemy odczytać dane z lokalnej bazy (offline).
      final cached = await _dbService.getCachedCharacters();
      if (cached.isNotEmpty) {
        setState(() {
          _characters
            ..clear()
            ..addAll(cached);
          _isOffline = true;
          _hasMore = false;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = e.message;
          _isLoading = false;
        });
      }
    }
  }

  /// Doładowanie kolejnej strony z API (paginacja).
  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _page + 1;
      final data = await _apiService.fetchCharacters(page: nextPage);
      await _dbService.cacheCharacters(data);
      setState(() {
        _page = nextPage;
        _characters.addAll(data);
        _hasMore = data.isNotEmpty;
        _isLoadingMore = false;
      });
    } on ApiException {
      // Przy doładowywaniu nie blokujemy ekranu — po prostu przerywamy.
      setState(() {
        _isLoadingMore = false;
        _hasMore = false;
      });
    }
  }

  void _openDetail(Character character) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CharacterDetailScreen(characterId: character.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick and Morty'),
        actions: [
          IconButton(
            tooltip: 'Odśwież',
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadInitial,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // 1. Stan ładowania
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Stan błędu (brak danych również w cache)
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadInitial);
    }

    // 3. Dane
    return Column(
      children: [
        if (_isOffline)
          Container(
            width: double.infinity,
            color: Colors.orange.shade100,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.wifi_off, size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  'Tryb offline — dane z pamięci lokalnej',
                  style: TextStyle(color: Colors.deepOrange),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadInitial,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _characters.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _characters.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final character = _characters[index];
                return CharacterCard(
                  character: character,
                  onTap: () => _openDetail(character),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
