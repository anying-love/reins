import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/l10n/app_localizations.dart';

class ModelDropdown extends StatelessWidget {
  final AiModel? currentModel;
  final ValueChanged<AiModel> onSelected;

  const ModelDropdown({
    super.key,
    required this.currentModel,
    required this.onSelected,
  });

  Future<void> _openPicker(BuildContext context) async {
    final model = await showModelSelectionSheet(
      context,
      currentModelId: currentModel?.id,
    );

    if (model != null && context.mounted) onSelected(model);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final label = currentModel == null
        ? l10n.modelSelectTitle
        : currentModel!.displayName ?? currentModel!.id;

    return Tooltip(
      message: l10n.modelSelectTitle,
      child: Material(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openPicker(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 232),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _providerMark(currentModel?.provider, colors, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<AiModel?> showModelSelectionSheet(
  BuildContext context, {
  String? currentModelId,
}) {
  final colors = Theme.of(context).colorScheme;
  return showModalBottomSheet<AiModel>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) => _ModelSelectionSheet(currentModelId: currentModelId),
  );
}

class _ModelSelectionSheet extends StatefulWidget {
  final String? currentModelId;

  const _ModelSelectionSheet({this.currentModelId});

  @override
  State<_ModelSelectionSheet> createState() => _ModelSelectionSheetState();
}

class _ModelSelectionSheetState extends State<_ModelSelectionSheet> {
  late final ChatProvider _chatProvider;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _manualModelController = TextEditingController();

  List<AiModel> _models = [];
  ApiException? _error;
  var _loading = true;
  var _didStartLoading = false;
  var _isAddingManually = false;

  List<AiModel> get _filteredModels {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _models;

    return _models.where((model) {
      return model.id.toLowerCase().contains(query) ||
          (model.displayName?.toLowerCase().contains(query) ?? false) ||
          (model.provider?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _chatProvider = context.read<ChatProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_loadModels());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _manualModelController.dispose();
    super.dispose();
  }

  Future<void> _loadModels({bool forceRefresh = false}) async {
    if (_didStartLoading && _loading) return;
    _didStartLoading = true;

    setState(() {
      _loading = true;
      _error = null;
    });

    if (!_chatProvider.hasApiConfig) {
      setState(() {
        _models = [];
        _loading = false;
      });
      return;
    }

    try {
      final models = await _chatProvider.fetchAvailableModels(
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;

      setState(() {
        _models = models;
        _error = null;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = ApiException(errorKey: ApiErrorKey.generic);
        _loading = false;
      });
    }
  }

  void _selectManualModel() {
    final id = _manualModelController.text.trim();
    if (id.isEmpty) return;
    Navigator.of(context).pop(AiModel(id: id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final colors = Theme.of(context).colorScheme;
    final availableHeight = math.max(
      0.0,
      media.size.height - media.viewInsets.bottom,
    );
    final sheetHeight = math.min(640.0, availableHeight * 0.88).toDouble();

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: sheetHeight,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.modelSelectTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.appClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.modelSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: colors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: _buildModelList(l10n)),
                const SizedBox(height: 8),
                _buildFooter(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModelList(AppLocalizations l10n) {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final models = _filteredModels;
    if (models.isEmpty) {
      final isUnsupported = _error?.errorKey == ApiErrorKey.modelsUnsupported;
      final message = _error != null && !isUnsupported
          ? l10n.modelFetchError
          : l10n.modelNoneFound;

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _error == null || isUnsupported
                    ? Icons.search_off_rounded
                    : Icons.cloud_off_outlined,
                size: 28,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: models.length,
      itemBuilder: (context, index) {
        final model = models[index];
        final subtitleParts = <String>[
          if (model.displayName != null && model.displayName != model.id)
            model.id,
          if (model.provider != null) model.provider!,
        ];

        return ListTile(
          enabled: model.isAvailable,
          selected: model.id == widget.currentModelId,
          selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
          selectedColor: Theme.of(context).colorScheme.onSecondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: _providerMark(model.provider, Theme.of(context).colorScheme),
          title: Text(
            model.displayName ?? model.id,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: subtitleParts.isEmpty
              ? null
              : Text(
                  subtitleParts.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: model.id == widget.currentModelId
              ? const Icon(Icons.check_rounded)
              : null,
          onTap: model.isAvailable
              ? () => Navigator.of(context).pop(model)
              : null,
        );
      },
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;

    if (_isAddingManually) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _manualModelController,
            autofocus: true,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _selectManualModel(),
            decoration: InputDecoration(
              hintText: l10n.apiModelManualHint,
              labelText: l10n.apiModelManualEntry,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _isAddingManually = false;
                  _manualModelController.clear();
                }),
                child: Text(l10n.appCancel),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _manualModelController.text.trim().isEmpty
                    ? null
                    : _selectManualModel,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.appSelect),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        TextButton.icon(
          onPressed: !_chatProvider.hasApiConfig || _loading
              ? null
              : () => _loadModels(forceRefresh: true),
          icon: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded),
          label: Text(l10n.modelRefresh),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () => setState(() => _isAddingManually = true),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.modelAddManually),
          style: TextButton.styleFrom(foregroundColor: colors.primary),
        ),
      ],
    );
  }
}

Widget _providerMark(String? provider, ColorScheme colors, {double size = 20}) {
  final normalizedProvider = provider?.trim();
  if (normalizedProvider == null || normalizedProvider.isEmpty) {
    return Icon(Icons.smart_toy_outlined, size: size, color: colors.onSurface);
  }

  final initial = String.fromCharCode(
    normalizedProvider.runes.first,
  ).toUpperCase();
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: colors.primaryContainer,
      shape: BoxShape.circle,
    ),
    child: Text(
      initial,
      style: TextStyle(
        color: colors.onPrimaryContainer,
        fontSize: size * 0.55,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
