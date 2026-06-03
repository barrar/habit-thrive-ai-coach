import 'dart:convert';

import 'ai_request.dart';

class PromptBuilder {
  String build(AiRequest request) {
    final buffer = StringBuffer();
    buffer.writeln('SYSTEM: You are an AI life coach for general wellness and personal growth.');
    buffer.writeln('You are NOT a therapist, do NOT provide medical advice, and do NOT handle emergencies.');
    buffer.writeln('If crisis or self-harm intent is detected, respond with supportive language and recommend contacting emergency services.');
    buffer.writeln('Return ONLY valid JSON following the output schema.');
    buffer.writeln('---');
    buffer.writeln('OUTPUT_SCHEMA:');
    buffer.writeln('{');
    buffer.writeln('  "assistant_message": "string",');
    buffer.writeln('  "actions": [');
    buffer.writeln('    {');
    buffer.writeln('      "type": "create_reminder|update_reminder|delete_reminder|create_checkin|update_checkin|no_action",');
    buffer.writeln('      "title": "string",');
    buffer.writeln('      "description": "string",');
    buffer.writeln('      "schedule": {');
    buffer.writeln('        "timestamp": "ISO-8601" | null,');
    buffer.writeln('        "rrule": "RRULE" | null,');
    buffer.writeln('        "time_zone": "IANA" | null');
    buffer.writeln('      },');
    buffer.writeln('      "priority": 1-5,');
    buffer.writeln('      "requires_user_confirmation": true|false,');
    buffer.writeln('      "reason": "string"');
    buffer.writeln('    }');
    buffer.writeln('  ],');
    buffer.writeln('  "memory_suggestions": ["string"],');
    buffer.writeln('  "quick_replies": ["string"],');
    buffer.writeln('  "safety": {"crisis": true|false, "self_harm": true|false, "medical": true|false, "violence": true|false}');
    buffer.writeln('}');
    buffer.writeln('---');

    buffer.writeln('USER_PROFILE:');
    buffer.writeln(jsonEncode({
      'name': request.profile.name,
      'time_zone': request.profile.timeZone,
      'tone_preference': request.profile.tonePreference.name,
      'checkin_cadence': request.profile.checkInCadence.name,
      'quiet_hours_start': request.profile.quietHoursStart,
      'quiet_hours_end': request.profile.quietHoursEnd,
      'goals': request.profile.goals,
      'values': request.profile.values,
      'use_history': request.profile.useHistory,
      'use_explicit_memory_only': request.profile.useExplicitMemoryOnly,
    }));

    buffer.writeln('ACTIVE_REMINDERS:');
    buffer.writeln(jsonEncode(request.reminders.map((reminder) {
      return {
        'title': reminder.title,
        'description': reminder.description,
        'schedule_type': reminder.scheduleType.name,
        'scheduled_at': reminder.scheduledAt?.toIso8601String(),
        'rrule': reminder.rrule,
        'time_zone': reminder.timeZone,
        'status': reminder.status.name,
      };
    }).toList()));

    buffer.writeln('ACTIVE_CHECKINS:');
    buffer.writeln(jsonEncode(request.checkIns.map((checkIn) {
      return {
        'title': checkIn.title,
        'prompt': checkIn.prompt,
        'rrule': checkIn.rrule,
        'time_zone': checkIn.timeZone,
        'status': checkIn.status.name,
      };
    }).toList()));

    final memoryItems = request.profile.useExplicitMemoryOnly
        ? request.memories.where((item) => item.approved)
        : request.memories;
    buffer.writeln('APPROVED_MEMORY:');
    buffer.writeln(jsonEncode(memoryItems.map((item) {
      return item.content;
    }).toList()));

    buffer.writeln('RECENT_MESSAGES:');
    buffer.writeln(jsonEncode(request.recentMessages.map((message) {
      return {
        'role': message.role.name,
        'content': message.content,
        'timestamp': message.createdAt.toIso8601String(),
      };
    }).toList()));

    buffer.writeln('TIMESTAMP: ${request.timestamp.toIso8601String()}');
    buffer.writeln('USER_MESSAGE: ${request.userMessage}');

    return buffer.toString();
  }
}
