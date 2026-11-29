import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/port_forward/port_forward_form.dart';
import 'package:fl_clash/views/tailscale/tailscale_peer_sheet.dart';
import 'package:fl_clash/views/tailscale/tailscale_taildrop_section.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

typedef _TailscaleUpdate<T> =
    TailscaleProps Function(TailscaleProps state, T value);

ConfigWriter<T> _tailscaleWriter<T>(_TailscaleUpdate<T> update) {
  return (ref, value) => ref
      .read(tailscaleSettingProvider.notifier)
      .update((state) => update(state, value));
}

class TailscaleView extends ConsumerStatefulWidget {
  const TailscaleView({
    super.key,
    this.showTaildrop,
    this.showAndroidStorageSettings,
    this.onOpenStorageSettings,
  });

  final bool? showTaildrop;
  final bool? showAndroidStorageSettings;
  final Future<bool?> Function()? onOpenStorageSettings;

  @override
  ConsumerState<TailscaleView> createState() => _TailscaleViewState();
}

class _TailscaleViewState extends ConsumerState<TailscaleView>
    with
        WidgetsBindingObserver,
        ActivePollingMixin<TailscaleView>,
        RouteMotionHoldMixin<TailscaleView> {
  late final ScrollController _scrollController;
  var _query = SearchQuery('');

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    if (system.isDesktop &&
        !ref.read(safeModeProvider) &&
        ref.read(tailscaleSettingProvider).enable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        unawaited(
          ref
              .read(taildropTransfersProvider.notifier)
              .drainDesktopInbox(notifyNew: false),
        );
      });
    }
    ref.listenManual(tailscaleSettingProvider.select((state) => state.enable), (
      previous,
      enabled,
    ) {
      if (enabled && previous == false) {
        _scheduleRefresh(silent: false);
      }
    });
    ref.listenManual(coreStatusProvider, (previous, next) {
      if (next == CoreStatus.connected &&
          previous != CoreStatus.connected &&
          ref.read(tailscaleSettingProvider).enable) {
        _scheduleRefresh(silent: true);
      }
    });
    ref.listenManual(appVisibleProvider, (previous, visible) {
      if (visible &&
          previous == false &&
          ref.read(tailscaleSettingProvider).enable) {
        _scheduleRefresh(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Duration get pollInterval => const Duration(seconds: 5);

  @override
  Future<void> poll(PollGuard isCurrent) async {
    if (!mounted ||
        isRouteMoving(context) ||
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        !ref.read(appVisibleProvider) ||
        ref.read(coreStatusProvider) != CoreStatus.connected ||
        !ref.read(tailscaleSettingProvider).enable) {
      return;
    }
    await ref.read(tailscaleMeshProvider.notifier).refresh(silent: true);
  }

  void _scheduleRefresh({required bool silent}) {
    updateWhenRouteSettled(() {
      if (!mounted) {
        return;
      }
      unawaited(
        ref.read(tailscaleMeshProvider.notifier).refresh(silent: silent),
      );
    });
  }

  Future<void> _handleSignIn() async {
    final l10n = context.appLocalizations;
    try {
      var url = ref.read(tailscaleMeshProvider).status?.authUrl ?? '';
      if (url.isEmpty) {
        url = await ref.read(tailscaleMeshProvider.notifier).startLogin() ?? '';
      }
      final uri = Uri.tryParse(url);
      if (uri == null ||
          (uri.scheme != 'http' && uri.scheme != 'https') ||
          uri.host.isEmpty) {
        dialogs.showBanner(
          l10n.tailscaleLoginUrlUnavailable,
          level: BannerLevel.warning,
        );
        return;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    }
  }

  Future<void> _handleSendFileToPeer([TailscalePeer? preselected]) async {
    final l10n = context.appLocalizations;
    var target = preselected;
    if (target == null) {
      final peers =
          ref.read(tailscaleMeshProvider).status?.peers ??
          const <TailscalePeer>[];
      final eligible = [
        for (final peer in peers)
          if (peer.online && peer.canReceiveFiles) peer,
      ];
      if (eligible.isEmpty) {
        dialogs.showBanner(l10n.taildropNoTargets, level: BannerLevel.warning);
        return;
      }
      target = await pushNestedPage<TailscalePeer>(
        context,
        SelectionSheet<TailscalePeer>(
          title: l10n.taildropSelectPeer,
          sections: [
            SelectionSection<TailscalePeer>(
              items: eligible,
              subtitleBuilder: (_, peer) => peer.primaryIp,
            ),
          ],
          labelBuilder: (peer) => peer.displayName,
          selectedOf: (_) => null,
          onSelected: (peer) => Navigator.of(context).pop(peer),
        ),
      );
      if (target == null || !mounted) {
        return;
      }
    }
    final files = await picker.pickFiles();
    if (files.isEmpty || !mounted) {
      return;
    }
    unawaited(
      ref
          .read(taildropTransfersProvider.notifier)
          .sendFiles(peer: target, files: files)
          .catchError((Object error) {
            dialogs.showBanner(error.toString(), level: BannerLevel.error);
          }),
    );
  }

  Future<void> _handleSelectExitNode() async {
    final l10n = context.appLocalizations;
    final status = ref.read(tailscaleMeshProvider).status;
    final settings = ref.read(tailscaleSettingProvider);
    final options = <({String value, String label, String? subtitle})>[
      (value: '', label: l10n.none, subtitle: null),
      (value: 'auto:any', label: l10n.tailscaleExitNodeAuto, subtitle: null),
      for (final peer in status?.peers ?? const <TailscalePeer>[])
        if (peer.exitNodeOption)
          (
            value: peer.primaryIp.isNotEmpty
                ? peer.primaryIp
                : peer.dnsName.trimRight().replaceAll(RegExp(r'\.+$'), ''),
            label: peer.displayName,
            subtitle: peer.primaryIp.isNotEmpty ? peer.primaryIp : peer.dnsName,
          ),
    ];
    final current = settings.exitNode.trim();
    if (current.isNotEmpty && !options.any((opt) => opt.value == current)) {
      options.add((value: current, label: current, subtitle: null));
    }

    final picked = await pushNestedPage<String>(
      context,
      SelectionSheet<String>(
        title: l10n.tailscaleExitNode,
        sections: [
          SelectionSection<String>(
            items: [for (final opt in options) opt.value],
            subtitleBuilder: (_, value) {
              for (final opt in options) {
                if (opt.value == value) {
                  return opt.subtitle;
                }
              }
              return null;
            },
          ),
        ],
        labelBuilder: (value) {
          for (final opt in options) {
            if (opt.value == value) {
              return opt.label;
            }
          }
          return value;
        },
        selectedOf: (_) => current,
        onSelected: (value) => Navigator.of(context).pop(value),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    try {
      await ref
          .read(tailscaleMeshProvider.notifier)
          .setExitNode(exitNode: picked);
    } catch (error) {
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    }
  }

  Future<void> _handleForwardPortToPeer(TailscalePeer peer) async {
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

  List<PopupMenuItem> _peerMenuItems(
    TailscalePeer peer, {
    required bool isActiveExitNode,
  }) {
    final l10n = context.appLocalizations;
    return [
      if (peer.primaryIp.isNotEmpty)
        PopupMenuItem(
          glyph: AppGlyphs.speed,
          label: l10n.tailscalePing,
          onPressed: () => unawaited(
            ref.read(tailscalePeerPingsProvider.notifier).pingPeer(peer),
          ),
        ),
      if (peer.primaryIp.isNotEmpty)
        copyMenuItem(l10n.tailscaleCopyIp, peer.primaryIp),
      if (peer.dnsName.isNotEmpty)
        copyMenuItem(l10n.tailscaleCopyMagicDns, peer.dnsName),
      if (peer.canReceiveFiles)
        PopupMenuItem(
          glyph: AppGlyphs.upload,
          label: l10n.taildropSendToPeer,
          onPressed: () => unawaited(_handleSendFileToPeer(peer)),
        ),
      if (peer.primaryIp.isNotEmpty)
        PopupMenuItem(
          glyph: AppGlyphs.exchanges,
          label: l10n.tailscaleForwardPortToPeer,
          onPressed: () => unawaited(_handleForwardPortToPeer(peer)),
        ),
      if (peer.exitNodeOption || isActiveExitNode)
        PopupMenuItem(
          glyph: AppGlyphs.proxies,
          label: isActiveExitNode
              ? l10n.tailscaleClearExitNode
              : l10n.tailscaleUseAsExitNode,
          onPressed: () => unawaited(
            ref
                .read(tailscaleMeshProvider.notifier)
                .setExitNode(
                  exitNode: isActiveExitNode
                      ? ''
                      : (peer.primaryIp.isNotEmpty
                            ? peer.primaryIp
                            : peer.dnsName.trimRight().replaceAll(
                                RegExp(r'\.+$'),
                                '',
                              )),
                )
                .catchError((Object error) {
                  dialogs.showBanner(
                    error.toString(),
                    level: BannerLevel.error,
                  );
                }),
          ),
        ),
    ];
  }

  String _exitNodeLabel(
    AppLocalizations l10n,
    TailscaleProps settings,
    TailscaleStatus? status,
  ) {
    final configured = settings.exitNode.trim();
    if (configured == 'auto:any') {
      return l10n.tailscaleExitNodeAuto;
    }
    for (final peer in status?.peers ?? const <TailscalePeer>[]) {
      if (peer.exitNode ||
          (status != null &&
              status.exitNodeId.isNotEmpty &&
              peer.id == status.exitNodeId) ||
          (configured.isNotEmpty &&
              (peer.tailscaleIps.contains(configured) ||
                  peer.dnsName.trimRight().replaceAll(RegExp(r'\.+$'), '') ==
                      configured))) {
        return peer.displayName;
      }
    }
    return configured.isEmpty ? l10n.none : configured;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final settings = ref.watch(tailscaleSettingProvider);
    final meshState = ref.watch(tailscaleMeshProvider);
    final pingState = ref.watch(tailscalePeerPingsProvider);
    final status = meshState.status;
    final peers = status?.peers ?? const <TailscalePeer>[];
    final onlineCount = peers.where((peer) => peer.online).length;
    final filteredPeers = _query.isEmpty
        ? peers
        : peers
              .whereMatches(
                _query,
                (peer) => [
                  peer.displayName,
                  peer.dnsName,
                  peer.os,
                  ...peer.tailscaleIps,
                  ...peer.primaryRoutes,
                ],
              )
              .toList();

    final taildropVisible = widget.showTaildrop ?? true;
    final showAndroidStorage =
        widget.showAndroidStorageSettings ?? system.isAndroid;
    final showLiveMesh = settings.enable || (status?.configured ?? false);

    return Scaffold(
      title: l10n.tailscale,
      searchState: showLiveMesh && peers.isNotEmpty
          ? AppBarSearchState(
              onSearch: (query) {
                setState(() {
                  _query = SearchQuery(query);
                });
              },
            )
          : null,
      iconActions: [
        if (showLiveMesh)
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: l10n.refresh,
            isLoading: meshState.loading,
            onPressed: () => unawaited(
              ref.read(tailscaleMeshProvider.notifier).refresh(silent: false),
            ),
          ),
        if (onlineCount > 0)
          IconButtonData(
            glyph: AppGlyphs.speed,
            tooltip: l10n.tailscalePingAll,
            onPressed: () => unawaited(
              ref
                  .read(tailscalePeerPingsProvider.notifier)
                  .pingAllOnline(peers),
            ),
          ),
        if (taildropVisible && status?.backendState == 'Running')
          IconButtonData(
            glyph: AppGlyphs.upload,
            tooltip: l10n.taildropSendFile,
            onPressed: () => unawaited(_handleSendFileToPeer()),
          ),
      ],
      body: Builder(
        builder: (context) => Scrollbar(
          controller: _scrollController,
          child: ArrivalCacheExtentBuilder(
            builder: (cacheExtent) => CustomScrollView(
              controller: _scrollController,
              scrollCacheExtent: cacheExtent,
              slivers: [
                SliverPadding(
                  padding: context.listInsets.page().copyWith(
                    top: context.sectionsTopPadding,
                    bottom: 16 + context.bottomInset,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      if (meshState.error case final error?)
                        SliverToBoxAdapter(child: ErrorBanner(message: error)),
                      if (showLiveMesh)
                        SliverToBoxAdapter(
                          child: _MeshStatusSection(
                            status: status,
                            startingLogin: meshState.startingLogin,
                            exitNodeLabel: _exitNodeLabel(
                              l10n,
                              settings,
                              status,
                            ),
                            onSignIn: () => unawaited(_handleSignIn()),
                            onSelectExitNode: () =>
                                unawaited(_handleSelectExitNode()),
                          ),
                        ),
                      if (showLiveMesh && filteredPeers.isNotEmpty)
                        generateSliverSection(
                          title:
                              '${l10n.tailscalePeers} · ${l10n.tailscalePeersSummary(onlineCount, peers.length)}',
                          items: filteredPeers,
                          itemBuilder: (peer) {
                            final ping = pingState.results[peer.id];
                            final pinging = pingState.pending.contains(peer.id);
                            final isExit =
                                peer.exitNode ||
                                (status != null &&
                                    status.exitNodeId.isNotEmpty &&
                                    status.exitNodeId == peer.id);
                            return MemoBuilder(
                              key: ValueKey(peer.id),
                              inputs: [peer, ping, pinging, isExit],
                              builder: (_) => ContextMenuRegion(
                                menuItems: _peerMenuItems(
                                  peer,
                                  isActiveExitNode: isExit,
                                ),
                                child: _TailscalePeerTile(
                                  peer: peer,
                                  ping: ping,
                                  isPinging: pinging,
                                  isActiveExitNode: isExit,
                                  onTap: () {
                                    unawaited(
                                      showNestedSheet<void>(
                                        context,
                                        builder: (_) => TailscalePeerSheet(
                                          initialPeer: peer,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        )
                      else if (showLiveMesh &&
                          status?.backendState == 'Running' &&
                          peers.isEmpty)
                        SliverToBoxAdapter(
                          child: generateSection(
                            title: l10n.tailscalePeers,
                            items: [
                              DecorationListItem(
                                title: Text(
                                  l10n.tailscaleNoPeers,
                                  style: context.listSubtitleStyle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (taildropVisible)
                        SliverToBoxAdapter(
                          child: TailscaleTaildropSection(
                            showAndroidStorageSettings: showAndroidStorage,
                            onSendFile: () =>
                                unawaited(_handleSendFileToPeer()),
                            onOpenStorageSettings: widget.onOpenStorageSettings,
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: generateSection(
                          title: l10n.settings,
                          last: true,
                          items: [
                            const _EnableItem(),
                            const _AuthKeyItem(),
                            const _ControlUrlItem(),
                            const _HostnameItem(),
                            const _EphemeralItem(),
                            ListItem(
                              title: Text(l10n.tailscaleExitNode),
                              subtitle: Text(
                                _exitNodeLabel(l10n, settings, status),
                              ),
                              trailing: const GlyphIcon(
                                AppGlyphs.chevronForward,
                              ),
                              onTap: () => unawaited(_handleSelectExitNode()),
                            ),
                            const _ExitNodeAllowLanItem(),
                            const _RoutesItem(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeshStatusSection extends StatelessWidget {
  const _MeshStatusSection({
    required this.status,
    required this.startingLogin,
    required this.exitNodeLabel,
    required this.onSignIn,
    required this.onSelectExitNode,
  });

  final TailscaleStatus? status;
  final bool startingLogin;
  final String exitNodeLabel;
  final VoidCallback onSignIn;
  final VoidCallback onSelectExitNode;

  ({String label, RecordTone tone}) _stateBadge(
    AppLocalizations l10n,
    String backendState,
  ) {
    return switch (backendState) {
      'Running' => (label: l10n.online, tone: RecordTone.success),
      'NeedsLogin' => (
        label: l10n.tailscaleNeedsLogin,
        tone: RecordTone.warning,
      ),
      'NeedsMachineAuth' => (
        label: l10n.tailscaleNeedsMachineAuth,
        tone: RecordTone.warning,
      ),
      'Starting' => (label: l10n.starting, tone: RecordTone.neutral),
      'Error' => (label: l10n.error, tone: RecordTone.error),
      'Stopped' => (label: l10n.stopped, tone: RecordTone.neutral),
      _ => (label: l10n.tailscaleNotConfigured, tone: RecordTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final current = status;
    final backendState = current?.backendState ?? 'Starting';
    final badge = _stateBadge(l10n, backendState);
    final self = current?.self;
    final needsLogin =
        backendState == 'NeedsLogin' ||
        (backendState != 'Running' &&
            current != null &&
            current.authUrl.isNotEmpty);

    return generateSection(
      title: l10n.tailscaleThisDevice,
      items: [
        DecorationListItem(
          title: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                self != null && self.displayName.isNotEmpty
                    ? self.displayName
                    : l10n.tailscale,
              ),
              RecordLabel(label: badge.label, tone: badge.tone),
            ],
          ),
          subtitle: self != null && self.tailscaleIps.isNotEmpty
              ? Text(
                  self.tailscaleIps.join(' · '),
                  style: context.listSubtitleStyle.toJetBrainsMono,
                )
              : null,
          onPressed: self != null && self.primaryIp.isNotEmpty
              ? () => dialogs.copy(self.primaryIp)
              : null,
        ),
        if (current != null && current.tailnetName.isNotEmpty)
          DetailRow.text(
            title: l10n.tailscaleTailnet,
            value: current.tailnetName,
          ),
        if (current != null && current.magicDnsSuffix.isNotEmpty)
          DetailRow.text(
            title: l10n.tailscaleMagicDns,
            value: current.magicDnsSuffix,
            copyable: true,
          ),
        ListItem(
          title: Text(l10n.tailscaleExitNode),
          subtitle: Text(exitNodeLabel),
          trailing: const GlyphIcon(AppGlyphs.chevronForward),
          onTap: onSelectExitNode,
        ),
        if (needsLogin)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: startingLogin ? null : onSignIn,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    const GlyphIcon(AppGlyphs.openExternal, fill: 1),
                    Text(l10n.tailscaleSignIn),
                  ],
                ),
              ),
            ),
          ),
        if (current != null && current.health.isNotEmpty)
          DetailRow.stacked(
            title: l10n.tailscaleHealth,
            value: current.health.join('\n'),
            leading: GlyphIcon(
              AppGlyphs.warning,
              color: context.colorScheme.warning,
            ),
          ),
      ],
    );
  }
}

class _TailscalePeerTile extends StatelessWidget {
  const _TailscalePeerTile({
    required this.peer,
    required this.ping,
    required this.isPinging,
    required this.isActiveExitNode,
    required this.onTap,
  });

  final TailscalePeer peer;
  final TailscalePingResult? ping;
  final bool isPinging;
  final bool isActiveExitNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final pathLabel = !peer.online
        ? l10n.offline
        : peer.isDirect
        ? 'Direct'
        : peer.relay.isNotEmpty
        ? l10n.tailscaleRelay(peer.relay.toUpperCase())
        : l10n.online;
    final pathTone = !peer.online
        ? RecordTone.neutral
        : peer.isDirect
        ? RecordTone.success
        : RecordTone.warning;

    return DecorationListItem(
      onPressed: onTap,
      leading: Container(
        width: 10,
        height: 10,
        decoration: ShapeDecoration(
          color: peer.online
              ? context.colorScheme.success
              : context.colorScheme.onSurfaceVariant.opacity60,
          shape: AppShape.full,
        ),
      ),
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(peer.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
          RecordLabel(label: pathLabel, tone: pathTone),
          if (isActiveExitNode)
            RecordLabel(
              label: l10n.tailscaleExitNode,
              tone: RecordTone.success,
            ),
        ],
      ),
      subtitle: Wrap(
        spacing: 8,
        runSpacing: 2,
        children: [
          if (peer.primaryIp.isNotEmpty)
            Text(
              peer.primaryIp,
              style: context.listSubtitleStyle.toJetBrainsMono,
            ),
          if (peer.os.isNotEmpty)
            Text(peer.os, style: context.listCaptionStyle),
          if (peer.primaryRoutes.isNotEmpty)
            Text(
              '${peer.primaryRoutes.length} ${l10n.tailscaleAdvertisedRoutes}',
              style: context.listCaptionStyle,
            ),
        ],
      ),
      trailing: isPinging
          ? Text(l10n.loading, style: context.listCaptionStyle)
          : ping != null && ping!.err.isEmpty && ping!.latencyMs > 0
          ? RecordLabel(
              label: '${ping!.latencyMs.toStringAsFixed(0)} ms',
              tone: RecordTone.success,
            )
          : const GlyphIcon(AppGlyphs.chevronForward),
    );
  }
}

class _EnableItem extends ConsumerWidget {
  const _EnableItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConfigToggleItem(
      title: (l) => l.tailscaleEnable,
      subtitle: (l) => l.tailscaleEnableDesc,
      selector: tailscaleSettingProvider.select((state) => state.enable),
      onChanged: _tailscaleWriter(
        (state, value) => state.copyWith(enable: value),
      ),
    );
  }
}

class _AuthKeyItem extends ConsumerWidget {
  const _AuthKeyItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final authKey = ref.watch(
      tailscaleSettingProvider.select((state) => state.authKey),
    );
    return ListItem.input(
      title: Text(l10n.tailscaleAuthKey),
      subtitle: Text(authKey.isEmpty ? l10n.none : '••••••••'),
      dialogTitle: l10n.tailscaleAuthKey,
      value: authKey,
      onChanged: (String? value) {
        if (value == null) return;
        ref
            .read(tailscaleSettingProvider.notifier)
            .update((state) => state.copyWith(authKey: value.trim()));
      },
    );
  }
}

class _ControlUrlItem extends ConsumerWidget {
  const _ControlUrlItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final controlUrl = ref.watch(
      tailscaleSettingProvider.select((state) => state.controlUrl),
    );
    final displayed = controlUrl.isEmpty
        ? kDefaultTailscaleControlUrl
        : controlUrl;
    return ListItem.input(
      title: Text(l10n.tailscaleControlUrl),
      subtitle: Text(displayed),
      dialogTitle: l10n.tailscaleControlUrl,
      value: controlUrl,
      resetValue: '',
      validator: (value) => isTailscaleControlUrlValid(value ?? '')
          ? null
          : l10n.tailscaleControlUrlInvalid,
      onChanged: (String? value) {
        if (value == null) return;
        final trimmed = value.trim();
        ref
            .read(tailscaleSettingProvider.notifier)
            .update(
              (state) => state.copyWith(
                controlUrl: trimmed == kDefaultTailscaleControlUrl
                    ? ''
                    : trimmed,
              ),
            );
      },
    );
  }
}

class _HostnameItem extends ConsumerWidget {
  const _HostnameItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConfigTextItem(
      title: (l) => l.tailscaleHostname,
      maxLength: TextInputLimits.name,
      selector: tailscaleSettingProvider.select((state) => state.hostname),
      normalize: (value) => value.trim(),
      onChanged: _tailscaleWriter(
        (state, value) => state.copyWith(hostname: value),
      ),
    );
  }
}

class _EphemeralItem extends ConsumerWidget {
  const _EphemeralItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConfigToggleItem(
      title: (l) => l.tailscaleEphemeral,
      subtitle: (l) => l.tailscaleEphemeralDesc,
      selector: tailscaleSettingProvider.select((state) => state.ephemeral),
      onChanged: _tailscaleWriter(
        (state, value) => state.copyWith(ephemeral: value),
      ),
    );
  }
}

class _ExitNodeAllowLanItem extends ConsumerWidget {
  const _ExitNodeAllowLanItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final allowLan = ref.watch(
      tailscaleSettingProvider.select((state) => state.exitNodeAllowLanAccess),
    );
    return ListItem.toggle(
      title: Text(l10n.tailscaleExitNodeAllowLan),
      subtitle: Text(l10n.tailscaleExitNodeAllowLanDesc),
      value: allowLan,
      onChanged: (value) {
        final exitNode = ref.read(tailscaleSettingProvider).exitNode;
        unawaited(
          ref
              .read(tailscaleMeshProvider.notifier)
              .setExitNode(exitNode: exitNode, allowLanAccess: value)
              .catchError((Object error) {
                dialogs.showBanner(error.toString(), level: BannerLevel.error);
              }),
        );
      },
    );
  }
}

class _RoutesItem extends ConsumerWidget {
  const _RoutesItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConfigListEditItem(
      title: (l) => l.tailscaleRoutes,
      itemMaxLength: TextInputLimits.cidr,
      itemValidator: (value, l) {
        final text = value?.trim() ?? '';
        return isTailscaleRouteValid(text)
            ? null
            : l.tailscaleRoutesInvalid(text);
      },
      selector: tailscaleSettingProvider.select((state) => state.routes),
      onChanged: _tailscaleWriter(
        (state, value) => state.copyWith(routes: value),
      ),
    );
  }
}
