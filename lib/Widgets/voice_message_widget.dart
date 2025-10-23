import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_colors.dart';

/// A reusable widget for displaying and playing voice messages in comments
class VoiceMessageWidget extends StatelessWidget {
  final String duration;
  final VoidCallback? onDelete;

  const VoiceMessageWidget({super.key, required this.duration, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play button with circular background
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.primaryBlue,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {
                // In a real implementation, this would play the actual audio
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Voice message playback would start here'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow, size: 18, color: Colors.white),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          const SizedBox(width: 12),
          // Waveform visualization (static for now)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(20, (index) {
                // Generate random heights for a static waveform look
                final height = 0.3 + (0.7 * (index % 3 == 0 ? 0.5 : 0.3));
                return Container(
                  width: 2,
                  height: 20 * height,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(1),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 12),
          // Duration display
          Text(
            duration,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            // Delete button
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete, size: 18, color: Colors.red),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }
}
