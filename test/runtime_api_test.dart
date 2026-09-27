import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/call/runtime_api.dart';

void main() {
  test('RuntimeSession parses session response with app_id', () {
    final json = {
      'status': 'started',
      'agent_id': 'agent_123',
      'character_id': 'raj-roommate-001',
      'character_name': 'Raj',
      'channel': 'kin-raj-channel',
      'uid': 1001,
      'rtc_token': 'test_token',
      'app_id': 'agora_app_123',
    };

    final session = RuntimeSession.fromJson(json);

    expect(session.agentId, 'agent_123');
    expect(session.characterId, 'raj-roommate-001');
    expect(session.characterName, 'Raj');
    expect(session.channel, 'kin-raj-channel');
    expect(session.uid, 1001);
    expect(session.rtcToken, 'test_token');
    expect(session.appId, 'agora_app_123');
  });
}
