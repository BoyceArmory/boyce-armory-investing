import 'package:flutter_test/flutter_test.dart';
import 'package:boyce_armory/features/chat/data/chat_rooms.dart';

void main() {
  Map<String, dynamic> config({bool visible = true, bool locked = false}) =>
      {'title':'Day trading','description':'Discussion','visible':visible,
       'locked':locked,'allowImages':false,'order':5};
  test('legacy rooms retained before configuration', () {
    expect(mergeChatRooms({}).map((r) => r.id), chatRooms.map((r) => r.id));
  });
  test('remote room creates, hides, renames and locks without changing ID', () {
    final list = mergeChatRooms({'day':config(locked:true),'general':config(visible:false)});
    expect(list.any((r)=>r.id=='general'), false);
    final day = list.singleWhere((r)=>r.id=='day');
    expect(day.title,'Day trading');
    expect(day.adminOnly,true);
    expect(day.allowImages,false);
    expect(mergeChatRooms({'general':config(visible:false)},includeHidden:true)
        .any((r)=>r.id=='general'),true);
  });
  test('protected broadcast room cannot be overridden', () {
    final room = mergeChatRooms({'admin_buys':config(visible:false)}).first;
    expect(room.id,'admin_buys');
    expect(room.broadcastPush,true);
    expect(room.adminOnly,true);
  });
}
