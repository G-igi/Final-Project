import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/character.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../widgets/character_card.dart' show statusColor, statusLabelPl;
import '../widgets/error_view.dart';

/// Ekran szczegółów postaci.
///
/// Realizuje drugie zapytanie REST — pobranie szczegółów pojedynczej
/// postaci po jej id. W razie braku sieci dane odczytywane są z cache.
class CharacterDetailScreen extends StatefulWidget {
  final int characterId;

  const CharacterDetailScreen({super.key, required this.characterId});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService.instance;

  Character? _character;
  bool _isLoading = true;
  bool _isOffline = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isOffline = false;
    });

    try {
      final data = await _apiService.fetchCharacterById(widget.characterId);
      await _dbService.cacheCharacters([data]);
      setState(() {
        _character = data;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      // Fallback do lokalnej bazy danych.
      final cached =
          await _dbService.getCachedCharacterById(widget.characterId);
      if (cached != null) {
        setState(() {
          _character = cached;
          _isOffline = true;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_character?.name ?? 'Szczegóły'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadDetail);
    }

    final c = _character!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Center(
            child: Hero(
              tag: 'character-${c.id}',
              child: CachedNetworkImage(
                imageUrl: c.image,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 300,
                  color: Colors.grey.shade300,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 300,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.person, size: 80),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: statusColor(c.status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${statusLabelPl(c.status)} • ${c.species}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _InfoTile(
                  icon: Icons.transgender,
                  label: 'Płeć',
                  value: _genderPl(c.gender),
                ),
                if (c.type.isNotEmpty)
                  _InfoTile(
                    icon: Icons.category,
                    label: 'Typ',
                    value: c.type,
                  ),
                _InfoTile(
                  icon: Icons.public,
                  label: 'Pochodzenie',
                  value: c.originName,
                ),
                _InfoTile(
                  icon: Icons.location_on,
                  label: 'Ostatnia lokalizacja',
                  value: c.locationName,
                ),
                _InfoTile(
                  icon: Icons.movie,
                  label: 'Liczba odcinków',
                  value: c.episodeCount.toString(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _genderPl(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return 'Mężczyzna';
      case 'female':
        return 'Kobieta';
      case 'genderless':
        return 'Bezpłciowy';
      default:
        return 'Nieznana';
    }
  }
}

/// Pojedynczy wiersz z informacją (ikona + etykieta + wartość).
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
