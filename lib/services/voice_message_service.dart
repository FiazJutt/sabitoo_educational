import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';

/// Service to handle voice message functionality for comments
class VoiceMessageService {
  // Voice recording state
  bool isRecording = false;
  bool isPaused = false;
  bool isPlaying = false;
  bool hasRecording = false;
  Duration recordingDuration = Duration.zero;

  // Voice recording components
  late AudioRecorder _audioRecorder;
  late AudioPlayer _audioPlayer;
  String? _audioFilePath;
  Timer? _recordingTimer;

  // Listeners for UI updates
  final List<VoidCallback> _listeners = [];

  VoiceMessageService() {
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();

    // Listen for playback completion
    _audioPlayer.onPlayerComplete
        .listen((event) {
          if (isPlaying) {
            isPlaying = false;
            _notifyListeners(); // Notify UI when playback completes
            print('Playback completed');
          }
        })
        .onError((error) {
          print('Audio player error: $error');
        });
  }

  // Add listener for UI updates
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  // Remove listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  /// Start recording a voice message
  Future<void> startRecording() async {
    // Check and request microphone permission
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      // Handle permission denied
      print('Microphone permission denied');
      return;
    }

    try {
      // Check if recorder is already recording
      if (await _audioRecorder.hasPermission()) {
        // Resume if paused, otherwise start new recording
        if (await _audioRecorder.isPaused()) {
          await resumeRecording();
          return;
        }

        // Stop any existing recording
        if (isRecording) {
          await stopRecording();
        }

        // Get temporary directory for audio file
        final tempDir = await getTemporaryDirectory();
        _audioFilePath =
            '${tempDir.path}/voice_message_${DateTime.now().millisecondsSinceEpoch}.m4a';

        // Start recording
        if (_audioFilePath != null) {
          await _audioRecorder.start(
            const RecordConfig(),
            path: _audioFilePath!,
          );
        }

        // Update state
        isRecording = true;
        isPaused = false; // Reset paused state
        hasRecording = false; // Reset hasRecording when starting new recording
        recordingDuration = Duration.zero;

        // Start timer to update recording duration
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          recordingDuration += const Duration(seconds: 1);
          _notifyListeners(); // Notify UI to update duration display
        });

        _notifyListeners(); // Notify UI to switch to recording UI
        print(
          'Started recording: isRecording=$isRecording, isPaused=$isPaused',
        );
      }
    } catch (e) {
      print('Error starting recording: $e');
      isRecording = false;
      isPaused = false;
      hasRecording = false;
      _notifyListeners();
    }
  }

  /// Pause recording
  Future<void> pauseRecording() async {
    try {
      if (isRecording && !isPaused) {
        await _audioRecorder.pause();
        isPaused = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to update pause/resume button
        print('Paused recording: isRecording=$isRecording, isPaused=$isPaused');
      }
    } catch (e) {
      print('Error pausing recording: $e');
    }
  }

  /// Resume recording
  Future<void> resumeRecording() async {
    try {
      if (isRecording && isPaused) {
        await _audioRecorder.resume();
        isPaused = false;

        // Resume timer to update recording duration
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          recordingDuration += const Duration(seconds: 1);
          _notifyListeners(); // Notify UI to update duration display
        });

        _notifyListeners(); // Notify UI to update pause/resume button
        print(
          'Resumed recording: isRecording=$isRecording, isPaused=$isPaused',
        );
      }
    } catch (e) {
      print('Error resuming recording: $e');
    }
  }

  /// Stop recording
  Future<void> stopRecording() async {
    print('VoiceMessageService: stopRecording called');
    print(
      'VoiceMessageService: Current state - isRecording=$isRecording, isPaused=$isPaused',
    );
    try {
      if (isRecording) {
        await _audioRecorder.stop();
        isRecording = false;
        isPaused = false;
        hasRecording = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to switch to recorded UI
        print(
          'VoiceMessageService: Stopped recording - isRecording=$isRecording, isPaused=$isPaused, hasRecording=$hasRecording',
        );
      } else {
        print('VoiceMessageService: Not currently recording, nothing to stop');
      }
    } catch (e) {
      print('VoiceMessageService: Error stopping recording: $e');
    }
  }

  /// Play the recorded voice message
  Future<void> playRecording() async {
    if (_audioFilePath == null || !hasRecording) {
      print(
        'No recording to play: _audioFilePath=$_audioFilePath, hasRecording=$hasRecording',
      );
      return;
    }

    try {
      if (isPlaying) {
        // Pause playback
        await _audioPlayer.pause();
        isPlaying = false;
        _notifyListeners(); // Notify UI to update play/pause button
        print('Paused playback');
      } else {
        // Start or resume playback
        if (_audioPlayer.state == PlayerState.stopped ||
            _audioPlayer.state == PlayerState.completed) {
          // Start new playback
          print('Starting new playback from file: $_audioFilePath');
          await _audioPlayer.play(DeviceFileSource(_audioFilePath!));
        } else {
          // Resume playback
          print('Resuming playback');
          await _audioPlayer.resume();
        }
        isPlaying = true;
        _notifyListeners(); // Notify UI to update play/pause button

        // Listen for playback completion
        _audioPlayer.onPlayerComplete.listen((event) {
          isPlaying = false;
          _notifyListeners(); // Notify UI when playback completes
          print('Playback completed');
        });
        print('Started/resumed playback: isPlaying=$isPlaying');
      }
    } catch (e) {
      print('Error playing recording: $e');
    }
  }

  /// Send the voice message (in a real implementation, this would upload to storage)
  Future<String?> sendVoiceMessage() async {
    print('VoiceMessageService: sendVoiceMessage called');
    print('_audioFilePath=$_audioFilePath, hasRecording=$hasRecording');
    if (_audioFilePath == null || !hasRecording) {
      print(
        'No recording to send: _audioFilePath=$_audioFilePath, hasRecording=$hasRecording',
      );
      return null;
    }

    try {
      // Return the formatted duration as the voice message content
      final durationText = formatDuration(recordingDuration);
      final voiceMessageText = '🎤 Voice message ($durationText)';

      // In a real implementation, you would:
      // 1. Upload the audio file to Firebase Storage
      // 2. Get the download URL
      // 3. Return the URL or some identifier for the voice message

      print('Sending voice message: $voiceMessageText');
      return voiceMessageText;
    } catch (e) {
      print('Error sending voice message: $e');
      return null;
    }
  }

  /// Discard the current recording
  void discardRecording() {
    print('Discarding recording');
    // Stop any ongoing playback
    if (isPlaying) {
      _audioPlayer.stop();
      isPlaying = false;
    }

    // Clean up audio file
    if (_audioFilePath != null) {
      try {
        File(_audioFilePath!).delete();
        print('Deleted audio file: $_audioFilePath');
      } catch (e) {
        // Handle file deletion error
        print('Error deleting audio file: $e');
      }
    }

    resetRecordingState();
  }

  /// Reset the recording state
  void resetRecordingState() {
    print('Resetting recording state');
    hasRecording = false;
    isPlaying = false;
    isRecording = false;
    isPaused = false;
    recordingDuration = Duration.zero;
    _audioFilePath = null;
    _recordingTimer?.cancel();
    _notifyListeners(); // Notify UI to switch back to normal input
  }

  /// Format duration for display
  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    // Show only minutes and seconds as per requirements
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  /// Dispose of resources
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _listeners.clear();
    print('Disposed VoiceMessageService');
  }
}
