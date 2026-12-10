import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/Services/services.dart';
import 'package:reins/Utils/api_base_url.dart';
import 'package:reins/Utils/error_message.dart';
import 'package:reins/l10n/app_localizations.dart';

/// 设置页中的 API 配置区块。
///
/// 用户只需要填写两样东西：OpenAI 兼容端点的地址和 API Key。
///
/// 模型在主界面选择：主界面自己拉取模型列表、保存选中的模型，
/// 并把它写进新建会话的记录里，请求中的 `model` 参数由此而来。
/// 设置页因此不再提供模型下拉框，避免同一个模型存在两处互相覆盖的入口。
class ApiSettings extends StatefulWidget {
  const ApiSettings({super.key});

  @override
  State<ApiSettings> createState() => _ApiSettingsState();
}

class _ApiSettingsState extends State<ApiSettings> {
  final _baseUrlController = TextEditingController();
  final _apiKeyController = TextEditingController();

  /// 密钥默认以掩码显示，用户可以切换可见或直接清空。
  bool _obscureApiKey = true;

  bool _isBusy = false;

  String? _baseUrlErrorText;
  String? _statusText;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();

    final settingsBox = Hive.box('settings');

    _baseUrlController.text =
        settingsBox.get(SettingsKeys.apiBaseUrl) as String? ?? '';
    _apiKeyController.text =
        settingsBox.get(SettingsKeys.apiKey) as String? ?? '';
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _apiKeyController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.apiTitle,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _baseUrlController,
          keyboardType: TextInputType.url,
          autocorrect: false,
          onChanged: (_) {
            setState(() {
              _baseUrlErrorText = null;
            });
          },
          decoration: InputDecoration(
            labelText: l10n.apiAddressLabel,
            hintText: l10n.apiAddressHint,
            border: const OutlineInputBorder(),
            errorText: _baseUrlErrorText,
          ),
          onTapOutside: (PointerDownEvent event) {
            FocusManager.instance.primaryFocus?.unfocus();
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _apiKeyController,
          obscureText: _obscureApiKey,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) {
            setState(() {});
          },
          decoration: InputDecoration(
            labelText: l10n.apiKeyLabel,
            helperText: l10n.apiKeyHint,
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: _obscureApiKey ? l10n.apiKeyShow : l10n.apiKeyHide,
                  icon: Icon(
                    _obscureApiKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() => _obscureApiKey = !_obscureApiKey);
                  },
                ),
                IconButton(
                  tooltip: l10n.apiKeyClear,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _apiKeyController.text.isEmpty
                      ? null
                      : () {
                          _apiKeyController.clear();
                          setState(() {});
                        },
                ),
              ],
            ),
          ),
          onTapOutside: (PointerDownEvent event) {
            FocusManager.instance.primaryFocus?.unfocus();
          },
        ),
        const SizedBox(height: 16),
        _buildActionButtons(l10n),
        if (_statusText != null) ...[
          const SizedBox(height: 12),
          Text(
            _statusText!,
            style: TextStyle(
              color: _statusIsError
                  ? Theme.of(context).colorScheme.error
                  : Colors.green,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(AppLocalizations l10n) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: [
        ElevatedButton.icon(
          onPressed: _isBusy ? null : _handleTestConnection,
          icon: const Icon(Icons.wifi_tethering),
          label: Text(l10n.apiTestConnection),
        ),
        ElevatedButton.icon(
          onPressed: _isBusy ? null : _handleSave,
          icon: const Icon(Icons.save_outlined),
          label: Text(l10n.appSave),
        ),
        if (_isBusy)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  /// Tests the values currently entered, without touching the saved ones.
  Future<void> _handleTestConnection() async {
    final l10n = AppLocalizations.of(context);

    final normalized = _validatedBaseUrl(l10n);
    if (normalized == null) return;

    setState(() {
      _isBusy = true;
      _statusText = null;
    });

    // A throwaway client keeps the saved configuration untouched while the
    // user is still typing.
    final probe = OpenAiService(
      config: ApiConfig(
        baseUrl: normalized,
        apiKey: _apiKeyController.text.trim(),
        timeout: const Duration(seconds: 30),
      ),
    );

    try {
      await probe.listModels();

      if (!mounted) return;

      _reportProbeResult(null);
    } on ApiException catch (error) {
      if (!mounted) return;

      _reportProbeResult(error);
    } catch (_) {
      if (!mounted) return;

      _reportProbeResult(null, failed: true);
    } finally {
      probe.dispose();
    }
  }

  /// Saves the configuration and checks that the new endpoint answers.
  ///
  /// The check runs right after the save, so a wrong address or key is
  /// reported immediately instead of failing on the next message. It also
  /// refreshes the cached model list, which the main screen reuses.
  Future<void> _handleSave() async {
    final l10n = AppLocalizations.of(context);

    final normalized = _validatedBaseUrl(l10n);
    if (normalized == null) return;

    setState(() {
      _isBusy = true;
      _statusText = null;
    });

    final chatProvider = context.read<ChatProvider>();

    try {
      await chatProvider.applyApiConfig(
        baseUrl: normalized,
        apiKey: _apiKeyController.text.trim(),
      );

      if (!mounted) return;

      await chatProvider.fetchAvailableModels(forceRefresh: true);

      if (!mounted) return;

      _reportProbeResult(null);
    } on ApiException catch (error) {
      if (!mounted) return;

      _reportProbeResult(error);
    } catch (_) {
      if (!mounted) return;

      _reportProbeResult(null, failed: true);
    }
  }

  /// Reports the outcome of an endpoint probe.
  ///
  /// An endpoint that publishes no model list is still reachable, so it counts
  /// as a successful connection: the main screen asks for the model name by
  /// hand in that case.
  void _reportProbeResult(ApiException? error, {bool failed = false}) {
    final l10n = AppLocalizations.of(context);

    final connected =
        !failed && (error == null || error.errorKey == ApiErrorKey.modelsUnsupported);

    setState(() {
      _isBusy = false;
      _statusIsError = !connected;
      _statusText = connected
          ? l10n.apiTestSuccess
          : error != null
          ? localizedErrorMessage(l10n, error)
          : l10n.errorGeneric;
    });
  }

  /// Validates the entered address and returns its normalized form.
  ///
  /// Returns `null` when the address is missing or unusable; the error is
  /// reported on the field itself.
  String? _validatedBaseUrl(AppLocalizations l10n) {
    final raw = _baseUrlController.text.trim();

    if (raw.isEmpty) {
      setState(() => _baseUrlErrorText = l10n.apiAddressRequired);
      return null;
    }

    final normalized = ApiBaseUrl.normalize(raw);
    if (normalized == null) {
      setState(() {
        _baseUrlErrorText = ApiBaseUrl.isInsecure(raw)
            ? l10n.apiAddressHttpsRequired
            : l10n.apiAddressInvalid;
      });
      return null;
    }

    if (_baseUrlErrorText != null) {
      setState(() => _baseUrlErrorText = null);
    }

    return normalized;
  }
}
