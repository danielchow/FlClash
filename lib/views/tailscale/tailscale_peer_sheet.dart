import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/port_forward/port_forward_form.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TailscalePeerSheet extends ConsumerStatefulWidget {
  const TailscalePeerSheet({super.key, required this.initialPeer});

  final TailscalePeer initialPeer;

  @override
  ConsumerState<TailscalePeerSheet> createState() => _TailscalePeerSheetState();
}

class _TailscalePeerSheetState extends ConsumerState<TailscalePeerSheet> {
  late final ScrollController _scrollController;
  var _pingType = TailscalePingType.disco;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  TailscalePeer _resolvePeer(TailscaleStatus? status) {
    final peers = status?.peers ?? const <TailscalePeer>[];
    for (final item in peers) {
      if (item.id == widget.initialPeer.id) {
        return item;
      }
    }
    return widget.initialPeer;
  }

  Future<void> _handlePing(TailscalePeer peer) async {
    await ref
        .read(tailscalePeerPingsProvider.notifier)
        .pingPeer(peer, type: _pingType);
  }

  Future<void> _handleSendFile(TailscalePeer peer) async {
    final files = await picker.pickFiles();
    if (files.isEmpty || !mounted) {
      return;
    }
    unawaited(
      ref
          .read(taildropTransfersProvider.notifier)
          .sendFiles(peer: peer, files: files)
          .catchError((Object error) {
            dialogs.showBanner(error.toString(), level: BannerLevel.error);
          }),
    );
  }

  Future<void> _handleForwardPort(TailscalePeer peer) async {
    final existing = ref.read(portForwardsProvider);
    final saved = await showPortForwardForm(
      context,
      existingRules: existing,
      initialName: peer.displayName,
      initialTargetHost: peer.primaryIp,
      initialProxy: kTailscaleName,
    );
    if (saved == null || !mounted) {
      return;
    }
    ref.read(portForwardsProvider.notifier).add(saved);
  }

  Future<void> _handleToggleExitNode(
    TailscalePeer peer, {
    required bool isActiveExitNode,
  }) async {
    final target = isActiveExitNode
        ? ''
        : (peer.primaryIp.isNotEmpty
              ? peer.primaryIp
              : peer.dnsName.trimRight().replaceAll(RegExp(r'\.+$'), ''));
    try {
      await ref
          .read(tailscaleMeshProvider.notifier)
          .setExitNode(exitNode: target);
    } catch (error) {
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    }
  }

  void _handleAddRoute(String route) {
    final l10n = context.appLocalizations;
    final current = ref.read(tailscaleSettingProvider).routes;
    if (current.contains(route)) {
      return;
    }
    ref
        .read(tailscaleSettingProvider.notifier)
        .update((state) => state.copyWith(routes: [...state.routes, route]));
    dialogs.showBanner(l10n.tailscaleRouteAdded(route));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final status = ref.watch(
      tailscaleMeshProvider.select((state) => state.status),
    );
    final peer = _resolvePeer(status);
    final pingState = ref.watch(tailscalePeerPingsProvider);
    final pingResult = pingState.results[peer.id];
    final pingError = pingState.errors[peer.id];
    final isPinging = pingState.pending.contains(peer.id);
    final settings = ref.watch(tailscaleSettingProvider);
    final isActiveExitNode =
        peer.exitNode ||
        (status != null &&
            status.exitNodeId.isNotEmpty &&
            status.exitNodeId == peer.id);

    final connectionText = !peer.online
        ? l10n.offline
        : peer.isDirect
        ? l10n.tailscalePingDirect(peer.curAddr)
        : peer.relay.isNotEmpty
        ? l10n.tailscalePingRelay(peer.relay.toUpperCase())
        : l10n.online;

    final pathTone = !peer.online
        ? RecordTone.neutral
        : peer.isDirect
        ? RecordTone.success
        : RecordTone.warning;

    return Scaffold(
      title: peer.displayName,
      body: ListView(
        controller: _scrollController,
        padding: context.listInsets.page().copyWith(
          top: context.sectionsTopPadding,
          bottom: 20 + context.bottomInset,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DetailHeader(
              well: (size) => LabelWell(
                label: peer.os.isNotEmpty
                    ? peer.os
                          .substring(0, peer.os.length > 3 ? 3 : peer.os.length)
                          .toUpperCase()
                    : 'TS',
                size: size,
              ),
              title: peer.displayName,
              subtitle: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  RecordLabel(
                    label: !peer.online
                        ? l10n.offline
                        : peer.isDirect
                        ? 'Direct'
                        : peer.relay.isNotEmpty
                        ? l10n.tailscaleRelay(peer.relay.toUpperCase())
                        : l10n.online,
                    tone: pathTone,
                  ),
                  if (peer.os.isNotEmpty) Text(peer.os),
                  if (isActiveExitNode)
                    RecordLabel(
                      label: l10n.tailscaleExitNode,
                      tone: RecordTone.success,
                    ),
                ],
              ),
            ),
          ),
          generateSection(
            title: l10n.tailscalePing,
            items: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    SegmentedControl<TailscalePingType>(
                      segments: [
                        (
                          TailscalePingType.disco,
                          TailscalePingType.disco.label,
                        ),
                        (TailscalePingType.tsmp, TailscalePingType.tsmp.label),
                        (
                          TailscalePingType.peerapi,
                          TailscalePingType.peerapi.label,
                        ),
                      ],
                      value: _pingType,
                      onChanged: (value) {
                        setState(() {
                          _pingType = value;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _PingResultSummary(
                            result: pingResult,
                            error: pingError,
                            isPinging: isPinging,
                          ),
                        ),
                        FilledButton(
                          onPressed: isPinging || peer.primaryIp.isEmpty
                              ? null
                              : () => unawaited(_handlePing(peer)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              const GlyphIcon(AppGlyphs.speed, fill: 1),
                              Text(l10n.tailscalePing),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          generateSection(
            items: [
              ListItem(
                leading: const GlyphIcon(AppGlyphs.upload),
                title: Text(l10n.taildropSendToPeer),
                subtitle: peer.canReceiveFiles
                    ? null
                    : Text(
                        peer.noFileSharingReason.isNotEmpty
                            ? peer.noFileSharingReason
                            : l10n.offline,
                      ),
                onTap: peer.canReceiveFiles
                    ? () => unawaited(_handleSendFile(peer))
                    : null,
              ),
              if (peer.primaryIp.isNotEmpty)
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.exchanges),
                  title: Text(l10n.tailscaleForwardPortToPeer),
                  subtitle: Text(
                    peer.primaryIp,
                    style: context.listSubtitleStyle.toJetBrainsMono,
                  ),
                  onTap: () => unawaited(_handleForwardPort(peer)),
                ),
              if (peer.exitNodeOption || isActiveExitNode)
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.proxies),
                  title: Text(
                    isActiveExitNode
                        ? l10n.tailscaleClearExitNode
                        : l10n.tailscaleUseAsExitNode,
                  ),
                  onTap: () => unawaited(
                    _handleToggleExitNode(
                      peer,
                      isActiveExitNode: isActiveExitNode,
                    ),
                  ),
                ),
            ],
          ),
          generateSection(
            items: [
              if (peer.tailscaleIps.isNotEmpty)
                DetailRow.text(
                  title: 'IP',
                  value: peer.tailscaleIps.join(', '),
                  copyable: true,
                ),
              if (peer.dnsName.isNotEmpty)
                DetailRow.stacked(
                  title: l10n.tailscaleMagicDns,
                  value: peer.dnsName,
                  copyable: true,
                ),
              DetailRow.text(
                title: l10n.tailscaleConnection,
                value: connectionText,
              ),
              DetailRow.text(
                title: l10n.tailscaleTraffic,
                value:
                    '↑ ${peer.txBytes.traffic.show} · ↓ ${peer.rxBytes.traffic.show}',
              ),
              if (peer.lastHandshake != null)
                DetailRow.text(
                  title: l10n.tailscaleLastHandshake,
                  value: peer.lastHandshake!.toLocal().showFull,
                ),
              if (peer.lastSeen != null)
                DetailRow.text(
                  title: l10n.tailscaleLastSeen,
                  value: peer.lastSeen!.toLocal().showFull,
                ),
              if (peer.tags.isNotEmpty)
                DetailRow.stacked(title: 'Tags', value: peer.tags.join(', ')),
            ],
            last: peer.primaryRoutes.isEmpty,
          ),
          if (peer.primaryRoutes.isNotEmpty)
            generateSection(
              title: l10n.tailscaleAdvertisedRoutes,
              last: true,
              items: [
                for (final route in peer.primaryRoutes)
                  DecorationListItem(
                    title: Text(
                      route,
                      style: AppTextStyle.subheadline
                          .of(context)
                          .toJetBrainsMono,
                    ),
                    trailing: settings.routes.contains(route)
                        ? GlyphIcon(
                            AppGlyphs.checkCircle,
                            color: context.colorScheme.success,
                          )
                        : Text(
                            l10n.tailscaleAddRoute,
                            style: AppTextStyle.footnote
                                .of(context, emphasized: true)
                                .copyWith(color: context.colorScheme.primary),
                          ),
                    onPressed: settings.routes.contains(route)
                        ? null
                        : () => _handleAddRoute(route),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PingResultSummary extends StatelessWidget {
  const _PingResultSummary({
    required this.result,
    required this.error,
    required this.isPinging,
  });

  final TailscalePingResult? result;
  final String? error;
  final bool isPinging;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    if (isPinging) {
      return Text(l10n.loading, style: context.listSubtitleStyle);
    }
    if (error != null && error!.isNotEmpty) {
      return Text(
        error!,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.listSubtitleStyle.copyWith(
          color: context.colorScheme.error,
        ),
      );
    }
    final current = result;
    if (current == null) {
      return Text(l10n.none, style: context.listSubtitleStyle);
    }
    final path = current.direct
        ? l10n.tailscalePingDirect(current.endpoint)
        : current.derpRegionCode.isNotEmpty
        ? l10n.tailscalePingRelay(current.derpRegionCode.toUpperCase())
        : l10n.online;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          '${current.latencyMs.toStringAsFixed(1)} ms',
          style: AppTextStyle.headline
              .of(context, emphasized: true)
              .toTabular
              .copyWith(color: context.colorScheme.success),
        ),
        Text(
          path,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.listCaptionStyle,
        ),
      ],
    );
  }
}
