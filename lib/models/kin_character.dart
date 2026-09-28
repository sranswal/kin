class KinCharacter {
  final String id;

  // Identity
  final String name;
  final int? age;
  final String role;
  final String appearance;

  // Personality
  final Personality personality;

  // Story
  final Story story;

  // Behavior
  final Behavior behavior;

  // Secrets
  final List<String> secrets;

  // Voice
  final VoiceProfile voice;

  // Languages
  final List<String> languages;

  // Runtime
  final CharacterState state;

  // Soft delete / Bin
  final String? deletedAt;

  bool get isInBin => deletedAt != null;

  const KinCharacter({
    required this.id,
    required this.name,
    this.age,
    required this.role,
    required this.appearance,
    required this.personality,
    required this.story,
    required this.behavior,
    required this.secrets,
    required this.voice,
    required this.languages,
    required this.state,
    this.deletedAt,
  });

  factory KinCharacter.fromJson(Map<String, dynamic> json) {
    return KinCharacter(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as int?,
      role: json['role'] as String? ?? '',
      appearance: json['appearance'] as String? ?? '',
      personality: Personality.fromJson(
        json['personality'] as Map<String, dynamic>? ?? {},
      ),
      story: Story.fromJson(
        json['story'] as Map<String, dynamic>? ?? {},
      ),
      behavior: Behavior.fromJson(
        json['behavior'] as Map<String, dynamic>? ?? {},
      ),
      secrets: (json['secrets'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      voice: VoiceProfile.fromJson(
        json['voice'] as Map<String, dynamic>? ?? {},
      ),
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      state: CharacterState.fromJson(
        json['state'] as Map<String, dynamic>? ?? {},
      ),
      deletedAt: json['deleted_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (age != null) 'age': age,
      'role': role,
      'appearance': appearance,
      'personality': personality.toJson(),
      'story': story.toJson(),
      'behavior': behavior.toJson(),
      'secrets': secrets,
      'voice': voice.toJson(),
      'languages': languages,
      'state': state.toJson(),
      if (deletedAt != null) 'deleted_at': deletedAt,
    };
  }
}

class Personality {
  final List<String> traits;
  final double humor;
  final double confidence;
  final double empathy;
  final double patience;
  final double emotionalVolatility;

  const Personality({
    required this.traits,
    this.humor = 0.5,
    this.confidence = 0.5,
    this.empathy = 0.5,
    this.patience = 0.5,
    this.emotionalVolatility = 0.5,
  });

  factory Personality.fromJson(Map<String, dynamic> json) {
    return Personality(
      traits: (json['traits'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      humor: (json['humor'] as num?)?.toDouble() ?? 0.5,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.5,
      empathy: (json['empathy'] as num?)?.toDouble() ?? 0.5,
      patience: (json['patience'] as num?)?.toDouble() ?? 0.5,
      emotionalVolatility:
          (json['emotional_volatility'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'traits': traits,
      'humor': humor,
      'confidence': confidence,
      'empathy': empathy,
      'patience': patience,
      'emotional_volatility': emotionalVolatility,
    };
  }
}

class Story {
  final String backstory;
  final List<String> relationships;
  final List<String> experiences;
  final List<String> goals;

  const Story({
    required this.backstory,
    required this.relationships,
    required this.experiences,
    required this.goals,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      backstory: json['backstory'] as String? ?? '',
      relationships: (json['relationships'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      experiences: (json['experiences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      goals: (json['goals'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'backstory': backstory,
      'relationships': relationships,
      'experiences': experiences,
      'goals': goals,
    };
  }
}

class Behavior {
  final List<String> rules;
  final List<String> likes;
  final List<String> dislikes;
  final List<String> triggers;
  final List<String> boundaries;

  const Behavior({
    required this.rules,
    required this.likes,
    required this.dislikes,
    required this.triggers,
    required this.boundaries,
  });

  factory Behavior.fromJson(Map<String, dynamic> json) {
    return Behavior(
      rules: (json['rules'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      likes: (json['likes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      dislikes: (json['dislikes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      triggers: (json['triggers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      boundaries: (json['boundaries'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rules': rules,
      'likes': likes,
      'dislikes': dislikes,
      'triggers': triggers,
      'boundaries': boundaries,
    };
  }
}

class VoiceProfile {
  final String provider;
  final String? voiceId;
  final String description;
  final String accent;
  final String tone;
  final String speakingStyle;
  final double energy;
  final double speed;

  const VoiceProfile({
    this.provider = 'gemini',
    this.voiceId,
    required this.description,
    required this.accent,
    required this.tone,
    required this.speakingStyle,
    this.energy = 0.5,
    this.speed = 1.0,
  });

  factory VoiceProfile.fromJson(Map<String, dynamic> json) {
    return VoiceProfile(
      provider: json['provider'] as String? ?? 'gemini',
      voiceId: json['voice_id'] as String?,
      description: json['description'] as String? ?? '',
      accent: json['accent'] as String? ?? '',
      tone: json['tone'] as String? ?? '',
      speakingStyle: json['speaking_style'] as String? ?? '',
      energy: (json['energy'] as num?)?.toDouble() ?? 0.5,
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provider': provider,
      if (voiceId != null) 'voice_id': voiceId,
      'description': description,
      'accent': accent,
      'tone': tone,
      'speaking_style': speakingStyle,
      'energy': energy,
      'speed': speed,
    };
  }
}

class CharacterState {
  final String currentEmotion;
  final double emotionalIntensity;
  final double relationshipScore;
  final List<String> memories;

  const CharacterState({
    this.currentEmotion = 'neutral',
    this.emotionalIntensity = 0.0,
    this.relationshipScore = 0.5,
    this.memories = const [],
  });

  factory CharacterState.fromJson(Map<String, dynamic> json) {
    return CharacterState(
      currentEmotion: json['current_emotion'] as String? ?? 'neutral',
      emotionalIntensity:
          (json['emotional_intensity'] as num?)?.toDouble() ?? 0.0,
      relationshipScore:
          (json['relationship_score'] as num?)?.toDouble() ?? 0.5,
      memories: (json['memories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_emotion': currentEmotion,
      'emotional_intensity': emotionalIntensity,
      'relationship_score': relationshipScore,
      'memories': memories,
    };
  }
}