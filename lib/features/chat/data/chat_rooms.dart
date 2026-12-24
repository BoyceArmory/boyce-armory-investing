import 'package:material_ui/material_ui.dart';

import '../../../core/constants/asset_paths.dart';
import 'chat_models.dart';

/// The rooms Boyce Armory ships with. Add or rename here.
const List<ChatRoomDef> chatRooms = <ChatRoomDef>[
  // Admin-only broadcast room: Jonathan posts screenshots of his real trades
  // and every post fires a push notification to all users in real time.
  // Read-only for everyone else. THIS IS THE PROOF-OF-CONCEPT CHANNEL.
  ChatRoomDef(
    id: 'admin_buys',
    title: 'ADMIN BUYS',
    description: 'Real-time screenshots of Boyce Armory trades. Every post pushes to your phone.',
    icon: Icons.bolt,
    iconAsset: AssetPaths.chatRoomAdminBuys,
    adminOnly: true,
    broadcastPush: true,
  ),
  ChatRoomDef(
    id: 'general',
    title: 'General Chat',
    description: 'Open community discussion.',
    icon: Icons.forum_outlined,
    iconAsset: AssetPaths.chatRoomGeneral,
  ),
  ChatRoomDef(
    id: 'gains',
    title: 'SHOW THEM GAINS',
    description: 'Post your screenshots. Celebrate the wins.',
    icon: Icons.trending_up,
    iconAsset: AssetPaths.chatRoomGains,
  ),
  ChatRoomDef(
    id: 'questions',
    title: 'Questions',
    description: 'Ask anything. Charts encouraged.',
    icon: Icons.help_outline,
    iconAsset: AssetPaths.chatRoomQuestions,
  ),
  ChatRoomDef(
    id: 'watchlist',
    title: 'Watchlist Talk',
    description: 'What is on your radar this week.',
    icon: Icons.visibility_outlined,
    iconAsset: AssetPaths.chatRoomWatchlist,
  ),
];

/// Merge remote definitions with existing room IDs; ADMIN BUYS stays fixed.
List<ChatRoomDef> mergeChatRooms(
  Map<String, Map<String, dynamic>> remote, {
  bool includeHidden = false,
}) {
  final rooms = {for (final room in chatRooms) room.id: room};
  final order = {
    for (var i = 0; i < chatRooms.length; i++) chatRooms[i].id: i * 10,
  };
  for (final entry in remote.entries) {
    final id = entry.key;
    if (id == 'admin_buys' || id.startsWith('call_')) continue;
    final data = entry.value;
    final title = data['title'];
    final description = data['description'];
    final position = data['order'];
    if (title is! String ||
        title.trim().isEmpty ||
        description is! String ||
        position is! int ||
        data['visible'] is! bool ||
        data['locked'] is! bool ||
        data['allowImages'] is! bool) {
      continue;
    }
    if (!includeHidden && data['visible'] == false) {
      rooms.remove(id);
      continue;
    }
    rooms[id] = ChatRoomDef(
      id: id,
      title: title,
      description: description,
      icon: rooms[id]?.icon ?? Icons.forum_outlined,
      adminOnly: data['locked'] == true,
      allowImages: data['allowImages'] == true,
    );
    order[id] = position;
  }
  return rooms.values.toList()..sort((a, b) {
    final n = (order[a.id] ?? 999).compareTo(order[b.id] ?? 999);
    return n != 0 ? n : a.id.compareTo(b.id);
  });
}
