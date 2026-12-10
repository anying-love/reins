import 'package:flutter/material.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Utils/error_message.dart';
import 'package:reins/l10n/app_localizations.dart';

class ChatError extends StatelessWidget {
  final ApiException error;
  final void Function() onRetry;

  const ChatError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.error,
        ),
        borderRadius: BorderRadius.circular(10.0),
      ),
      padding: EdgeInsets.all(10.0),
      margin: EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localizedErrorMessage(l10n, error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 10.0),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.appRetry),
          ),
        ],
      ),
    );
  }
}
