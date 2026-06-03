import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/character.dart';

/// Zwraca kolor odpowiadający statusowi postaci.
Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'alive':
      return const Color(0xFF55CC44);
    case 'dead':
      return const Color(0xFFD63D2E);
    default:
      return const Color(0xFF9E9E9E);
  }
}

/// Tłumaczy status na język polski (do wyświetlenia w UI).
String statusLabelPl(String status) {
  switch (status.toLowerCase()) {
    case 'alive':
      return 'Żywy';
    case 'dead':
      return 'Martwy';
    default:
      return 'Nieznany';
  }
}

/// Karta pojedynczej postaci wyświetlana na liście.
class CharacterCard extends StatelessWidget {
  final Character character;
  final VoidCallback onTap;

  const CharacterCard({
    super.key,
    required this.character,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Hero(
              tag: 'character-${character.id}',
              child: CachedNetworkImage(
                imageUrl: character.image,
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 96,
                  height: 96,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 96,
                  height: 96,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.person, size: 40),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      character.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: statusColor(character.status),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${statusLabelPl(character.status)} • ${character.species}',
                            style: TextStyle(color: Colors.grey.shade700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
