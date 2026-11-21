import 'package:flutter/material.dart';

class FolderIconOption {
  const FolderIconOption(this.key, this.icon, this.label);
  final String key;
  final IconData icon;
  final String label;
}

const folderIconOptions = <FolderIconOption>[
  FolderIconOption('folder', Icons.folder, 'Carpeta'),
  FolderIconOption('star', Icons.star, 'Favorito'),
  FolderIconOption('bookmark', Icons.bookmark, 'Marcador'),
  FolderIconOption('work', Icons.work, 'Trabajo'),
  FolderIconOption('school', Icons.school, 'Estudio'),
  FolderIconOption('code', Icons.code, 'Código'),
  FolderIconOption('video', Icons.play_circle, 'Videos'),
  FolderIconOption('music', Icons.music_note, 'Música'),
  FolderIconOption('image', Icons.image, 'Imágenes'),
  FolderIconOption('article', Icons.article, 'Artículos'),
  FolderIconOption('shopping', Icons.shopping_bag, 'Compras'),
  FolderIconOption('travel', Icons.flight, 'Viajes'),
  FolderIconOption('food', Icons.restaurant, 'Comida'),
  FolderIconOption('fitness', Icons.fitness_center, 'Fitness'),
  FolderIconOption('home', Icons.home, 'Casa'),
  FolderIconOption('idea', Icons.lightbulb, 'Ideas'),
  FolderIconOption('money', Icons.savings, 'Finanzas'),
  FolderIconOption('game', Icons.sports_esports, 'Juegos'),
  FolderIconOption('news', Icons.newspaper, 'Noticias'),
  FolderIconOption('link', Icons.link, 'Links'),
];

IconData folderIconData(String? key) {
  for (final opt in folderIconOptions) {
    if (opt.key == key) return opt.icon;
  }
  return Icons.folder;
}

Widget buildFolderIcon(String? key, {double size = 24, Color? color}) {
  final data = folderIconData(key);
  return Icon(data, size: size, color: color);
}
