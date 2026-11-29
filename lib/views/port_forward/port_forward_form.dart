import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _PortForwardField { listenHost, listenPort, targetHost, targetPort }

enum _ListenHostPreset { loopbackV4, allInterfaces, loopbackV6, custom }

Future<PortForward?> showPortForwardForm(
  BuildContext context, {
  PortForward? rule,
  required List<PortForward> existingRules,
  bool isDuplicate = false,
  String? initialName,
  String? initialTargetHost,
  String? initialProxy,
}) {
  return showFormSheet<PortForward>(
    context: context,
    builder: (_) => _PortForwardForm(
      rule: rule,
      existingRules: existingRules,
      isDuplicate: isDuplicate,
      initialName: initialName,
      initialTargetHost: initialTargetHost,
      initialProxy: initialProxy,
    ),
  );
}

class _PortForwardForm extends ConsumerStatefulWidget {
  const _PortForwardForm({
    this.rule,
    required this.existingRules,
    this.isDuplicate = false,
    this.initialName,
    this.initialTargetHost,
    this.initialProxy,
  });

  final PortForward? rule;
  final List<PortForward> existingRules;
  final bool isDuplicate;
  final String? initialName;
  final String? initialTargetHost;
  final String? initialProxy;

  @override
  ConsumerState<_PortForwardForm> createState() => _PortForwardFormState();
}

class _PortForwardFormState extends ConsumerState<_PortForwardForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _listenHostController;
  late final TextEditingController _listenPortController;
  late final TextEditingController _targetHostController;
  late final TextEditingController _targetPortController;

  late bool _enable;
  late PortForwardNetwork _network;
  late _ListenHostPreset _listenPreset;
  late String _proxy;
  var _attempted = false;

  @override
  void initState() {
    super.initState();
    final rule = widget.rule;
    final initialListenHost = rule?.listenHost ?? localhost;
    _listenPreset = _presetForHost(initialListenHost);
    _nameController = TextEditingController(
      text: rule?.name ?? widget.initialName ?? '',
    );
    _listenHostController = TextEditingController(text: initialListenHost);
    _listenPortController = TextEditingController(
      text: rule != null ? rule.listenPort.toString() : '',
    );
    _targetHostController = TextEditingController(
      text: rule?.targetHost ?? widget.initialTargetHost ?? '',
    );
    _targetPortController = TextEditingController(
      text: rule != null ? rule.targetPort.toString() : '',
    );
    _enable = rule?.enable ?? true;
    _network = rule?.network ?? PortForwardNetwork.tcp;
    _proxy = rule?.proxy ?? widget.initialProxy ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _listenHostController.dispose();
    _listenPortController.dispose();
    _targetHostController.dispose();
    _targetPortController.dispose();
    super.dispose();
  }

  static _ListenHostPreset _presetForHost(String host) {
    return switch (canonicalizeListenHost(host)) {
      localhost || null => _ListenHostPreset.loopbackV4,
      '0.0.0.0' => _ListenHostPreset.allInterfaces,
      '::1' => _ListenHostPreset.loopbackV6,
      _ => _ListenHostPreset.custom,
    };
  }

  String _effectiveListenHost() {
    return switch (_listenPreset) {
      _ListenHostPreset.loopbackV4 => localhost,
      _ListenHostPreset.allInterfaces => '0.0.0.0',
      _ListenHostPreset.loopbackV6 => '::1',
      _ListenHostPreset.custom => _listenHostController.text.trim(),
    };
  }

  bool get _isNonLoopbackListenHost {
    final canonical = canonicalizeListenHost(_effectiveListenHost());
    return canonical != null && canonical != localhost && canonical != '::1';
  }

  ({_PortForwardField field, String message})? _issue() {
    final l10n = context.appLocalizations;
    final listenHost = canonicalizeListenHost(_effectiveListenHost());
    if (listenHost == null) {
      return (
        field: _PortForwardField.listenHost,
        message: l10n.portForwardInvalidListenHost,
      );
    }
    final listenPort = int.tryParse(_listenPortController.text.trim());
    if (!isValidPort(listenPort)) {
      return (
        field: _PortForwardField.listenPort,
        message: l10n.portForwardInvalidPort,
      );
    }
    final targetHost = stripHostBrackets(_targetHostController.text);
    if (!isValidTargetHost(targetHost)) {
      return (
        field: _PortForwardField.targetHost,
        message: l10n.portForwardInvalidTargetHost,
      );
    }
    final targetPort = int.tryParse(_targetPortController.text.trim());
    if (!isValidPort(targetPort)) {
      return (
        field: _PortForwardField.targetPort,
        message: l10n.portForwardInvalidPort,
      );
    }
    final candidate = _buildRule(
      listenHost: listenHost,
      listenPort: listenPort!,
      targetHost: targetHost,
      targetPort: targetPort!,
    );
    final conflict = findPortForwardConflict(candidate, widget.existingRules);
    if (conflict != null) {
      return (
        field: _PortForwardField.listenPort,
        message: l10n.portForwardConflict(conflict.displayTitle),
      );
    }
    return null;
  }

  PortForward _buildRule({
    required String listenHost,
    required int listenPort,
    required String targetHost,
    required int targetPort,
  }) {
    return PortForward(
      id: widget.rule?.id ?? uniqueId,
      name: _nameController.text.trim(),
      enable: _enable,
      network: _network,
      listenHost: listenHost,
      listenPort: listenPort,
      targetHost: targetHost,
      targetPort: targetPort,
      proxy: _proxy.trim(),
    );
  }

  void _handleSubmit() {
    if (_issue() != null) {
      setState(() {
        _attempted = true;
      });
      return;
    }
    final listenHost = canonicalizeListenHost(_effectiveListenHost())!;
    final listenPort = int.parse(_listenPortController.text.trim());
    final targetHost = stripHostBrackets(_targetHostController.text);
    final targetPort = int.parse(_targetPortController.text.trim());
    Navigator.of(context).pop(
      _buildRule(
        listenHost: listenHost,
        listenPort: listenPort,
        targetHost: targetHost,
        targetPort: targetPort,
      ),
    );
  }

  Future<void> _pickTailscalePeer(List<TailscalePeer> peers) async {
    final l10n = context.appLocalizations;
    final selectable = [
      for (final peer in peers)
        if (peer.primaryIp.isNotEmpty) peer,
    ];
    if (selectable.isEmpty) {
      return;
    }
    final picked = await pushNestedPage<TailscalePeer>(
      context,
      SelectionSheet<TailscalePeer>(
        title: l10n.portForwardPickTailscalePeer,
        sections: [
          SelectionSection<TailscalePeer>(
            items: selectable,
            subtitleBuilder: (_, peer) => peer.primaryIp,
          ),
        ],
        labelBuilder: (peer) => peer.displayName,
        selectedOf: (_) => null,
        onSelected: (peer) => Navigator.of(context).pop(peer),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _targetHostController.text = picked.primaryIp;
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = picked.displayName;
      }
      if (ref.read(tailscaleSettingProvider).enable) {
        _proxy = kTailscaleName;
      }
    });
  }

  Future<void> _pickOutbound() async {
    final l10n = context.appLocalizations;
    final tailscaleEnabled = ref.read(tailscaleSettingProvider).enable;
    final groups = ref.read(groupsProvider);
    final builtins = <String>[
      '',
      'DIRECT',
      if (tailscaleEnabled) kTailscaleName,
    ];
    final groupNames = <String>[];
    final seen = <String>{...builtins};
    for (final group in groups) {
      if (seen.add(group.name)) {
        groupNames.add(group.name);
      }
    }
    final proxyNames = <String>[];
    for (final group in groups) {
      for (final proxy in group.all) {
        if (seen.add(proxy.name)) {
          proxyNames.add(proxy.name);
        }
      }
    }
    if (_proxy.isNotEmpty && seen.add(_proxy)) {
      builtins.add(_proxy);
    }

    final sections = <SelectionSection<String>>[
      SelectionSection<String>(items: builtins),
      if (groupNames.isNotEmpty)
        SelectionSection<String>(label: l10n.proxyGroup, items: groupNames),
      if (proxyNames.isNotEmpty)
        SelectionSection<String>(label: l10n.proxies, items: proxyNames),
    ];

    final picked = await pushNestedPage<String>(
      context,
      SelectionSheet<String>(
        title: l10n.portForwardOutbound,
        sections: sections,
        labelBuilder: (value) =>
            value.isEmpty ? l10n.portForwardFollowRules : value,
        selectedOf: (_) => _proxy,
        onSelected: (value) => Navigator.of(context).pop(value),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _proxy = picked;
    });
  }

  String _presetLabel(AppLocalizations l10n, _ListenHostPreset preset) {
    return switch (preset) {
      _ListenHostPreset.loopbackV4 => l10n.portForwardListenHostLocal,
      _ListenHostPreset.allInterfaces => l10n.portForwardListenHostLan,
      _ListenHostPreset.loopbackV6 => l10n.portForwardListenHostLoopbackV6,
      _ListenHostPreset.custom => l10n.portForwardListenHostCustom,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final issue = _attempted ? _issue() : null;
    final peers = ref.watch(
      tailscaleMeshProvider.select(
        (state) => state.status?.peers ?? const <TailscalePeer>[],
      ),
    );
    final hasPeers = peers.any((peer) => peer.primaryIp.isNotEmpty);

    return FormPage(
      title: widget.rule == null || widget.isDuplicate
          ? l10n.portForwardAdd
          : l10n.portForwardEdit,
      onSave: _handleSubmit,
      error: issue?.message,
      children: [
        generateSection(
          title: l10n.basicInfo,
          items: [
            FormRow(
              title: l10n.name,
              trailing: FormRowTextField(
                controller: _nameController,
                autofocus: widget.rule == null,
                hintText: l10n.optional,
                textInputAction: TextInputAction.next,
                inputFormatters: TextInputLimits.limit(TextInputLimits.name),
              ),
            ),
            ListItem<PortForwardNetwork>.options(
              title: Text(l10n.protocol),
              options: PortForwardNetwork.values,
              value: _network,
              textBuilder: (network) => network.label,
              onChanged: (network) {
                setState(() {
                  _network = network;
                });
              },
            ),
            FormRow(
              title: l10n.enabled,
              onPressed: () {
                setState(() {
                  _enable = !_enable;
                });
              },
              trailing: Switch(
                value: _enable,
                onChanged: (value) {
                  setState(() {
                    _enable = value;
                  });
                },
              ),
            ),
          ],
        ),
        generateSection(
          title: l10n.portForwardListenHost,
          footer: _isNonLoopbackListenHost
              ? l10n.portForwardListenHostWarning
              : null,
          items: [
            ListItem<_ListenHostPreset>.options(
              title: Text(l10n.portForwardListenHost),
              options: _ListenHostPreset.values,
              value: _listenPreset,
              textBuilder: (preset) => _presetLabel(l10n, preset),
              onChanged: (preset) {
                setState(() {
                  _listenPreset = preset;
                  if (preset != _ListenHostPreset.custom) {
                    _listenHostController.text = _effectiveListenHost();
                  }
                });
              },
            ),
            if (_listenPreset == _ListenHostPreset.custom)
              FormRow(
                title: l10n.portForwardListenHostCustom,
                invalid: issue?.field == _PortForwardField.listenHost,
                trailing: FormRowTextField(
                  controller: _listenHostController,
                  hintText: localhost,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  inputFormatters: TextInputLimits.limit(
                    TextInputLimits.dnsListen,
                  ),
                  onChanged: (_) {
                    setState(() {});
                  },
                ),
              ),
            FormRow(
              title: l10n.portForwardListenPort,
              invalid: issue?.field == _PortForwardField.listenPort,
              trailing: FormRowTextField(
                controller: _listenPortController,
                hintText: '8080',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: TextInputLimits.digitsOnly(
                  TextInputLimits.port,
                ),
                onChanged: (_) {
                  if (_attempted) {
                    setState(() {});
                  }
                },
              ),
            ),
          ],
        ),
        generateSection(
          title: l10n.portForwardTargetHost,
          last: true,
          items: [
            FormRow(
              title: l10n.portForwardTargetHost,
              invalid: issue?.field == _PortForwardField.targetHost,
              trailing: FormRowTextField(
                controller: _targetHostController,
                hintText: '100.64.0.1',
                autocorrect: false,
                textInputAction: TextInputAction.next,
                inputFormatters: TextInputLimits.limit(TextInputLimits.domain),
                onChanged: (_) {
                  if (_attempted) {
                    setState(() {});
                  }
                },
              ),
            ),
            if (hasPeers)
              ListItem(
                leading: const GlyphIcon(AppGlyphs.connections),
                title: Text(l10n.portForwardPickTailscalePeer),
                trailing: const GlyphIcon(AppGlyphs.chevronForward),
                onTap: () => _pickTailscalePeer(peers),
              ),
            FormRow(
              title: l10n.portForwardTargetPort,
              invalid: issue?.field == _PortForwardField.targetPort,
              trailing: FormRowTextField(
                controller: _targetPortController,
                hintText: '80',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: TextInputLimits.digitsOnly(
                  TextInputLimits.port,
                ),
                onChanged: (_) {
                  if (_attempted) {
                    setState(() {});
                  }
                },
                onFieldSubmitted: (_) => _handleSubmit(),
              ),
            ),
            FormRow(
              title: l10n.portForwardOutbound,
              onPressed: _pickOutbound,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(
                      _proxy.isEmpty ? l10n.portForwardFollowRules : _proxy,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.listValueStyle,
                    ),
                  ),
                  const GlyphIcon(AppGlyphs.chevronForward),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
