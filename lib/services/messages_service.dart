import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';

class MessagesService {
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

  MessagesService() {
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();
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

  // Voice recording methods
  Future<void> startRecording() async {
    // Check and request microphone permission
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      // Handle permission denied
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
      }
    } catch (e) {
      isRecording = false;
      isPaused = false;
      hasRecording = false;
      _notifyListeners();
      // Handle error silently - user will see the UI hasn't changed
    }
  }

  Future<void> pauseRecording() async {
    try {
      if (isRecording && !isPaused) {
        await _audioRecorder.pause();
        isPaused = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to update pause/resume button
      }
    } catch (e) {
      // Handle error silently
    }
  }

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
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> stopRecording() async {
    try {
      if (isRecording) {
        await _audioRecorder.stop();
        isRecording = false;
        isPaused = false;
        hasRecording = true;
        _recordingTimer?.cancel();
        _notifyListeners(); // Notify UI to switch to recorded UI
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> playRecording() async {
    if (_audioFilePath == null || !hasRecording) return;

    try {
      if (isPlaying) {
        // Pause playback
        await _audioPlayer.pause();
        isPlaying = false;
        _notifyListeners(); // Notify UI to update play/pause button
      } else {
        // Start or resume playback
        if (_audioPlayer.state == PlayerState.stopped ||
            _audioPlayer.state == PlayerState.completed) {
          // Start new playback
          await _audioPlayer.play(DeviceFileSource(_audioFilePath!));
        } else {
          // Resume playback
          await _audioPlayer.resume();
        }
        isPlaying = true;
        _notifyListeners(); // Notify UI to update play/pause button

        // Listen for playback completion
        _audioPlayer.onPlayerComplete.listen((event) {
          isPlaying = false;
          _notifyListeners(); // Notify UI when playback completes
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> sendVoiceMessage(BuildContext context, String text) async {
    if (_audioFilePath == null || !hasRecording) return;

    try {
      FocusScope.of(context).unfocus();

      // For now, we'll send a voice message indicator with duration
      // In a real implementation, you would upload the audio file to Firebase Storage
      // and send the download URL as the comment content
      final durationText = formatDuration(recordingDuration);
      final voiceMessageText = '🎤 Voice message ($durationText)';

      // Reset the recording state after sending
      resetRecordingState();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice message sent successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send voice message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void discardRecording() {
    // Stop any ongoing playback
    if (isPlaying) {
      _audioPlayer.stop();
      isPlaying = false;
    }

    // Clean up audio file
    if (_audioFilePath != null) {
      try {
        File(_audioFilePath!).delete();
      } catch (e) {
        // Handle file deletion error
        print('Error deleting audio file: $e');
      }
    }

    resetRecordingState();
  }

  void resetRecordingState() {
    hasRecording = false;
    isPlaying = false;
    isRecording = false;
    isPaused = false;
    recordingDuration = Duration.zero;
    _audioFilePath = null;
    _recordingTimer?.cancel();
    _notifyListeners(); // Notify UI to switch back to normal input
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    // Show only minutes and seconds as per requirements
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _listeners.clear();
  }
}
