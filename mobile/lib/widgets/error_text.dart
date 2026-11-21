// An error message under a form: pink-deep text with an icon (never color alone).
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true, // TalkBack reads it out when it appears
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2, right: Space.sm),
            child: Icon(Icons.error_outline, size: 20, color: AppColors.pinkDeep),
          ),
          Expanded(child: Text(message, style: AppText.body.copyWith(color: AppColors.pinkDeep, fontSize: 16))),
        ],
      ),
    );
  }
}
