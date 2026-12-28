package io.github.bertaudnathan.ytmusic_client

import com.ryanheise.audioservice.AudioServiceActivity

// Partage le moteur Flutter avec le service de lecture d'audio_service
// (US-PLAYER-02, ADR 0012).
class MainActivity : AudioServiceActivity()
