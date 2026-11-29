import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'port_forward_form.dart';

class PortForwardView extends ConsumerStatefulWidget {
  const PortForwardView({super.key});

  @override
  ConsumerState<PortForwardView> createState() => _PortForwardViewState();
}

class _PortForwardViewState extends ConsumerState<PortForwardView>
    with
        WidgetsBindingObserver,
        ActivePollingMixin<PortForwardView>,
        RouteMotionHoldMixin<PortForwardView> {
  late final ScrollController _scrollController;
  var _query = SearchQuery('');
  var _selected = <String>{};

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    ref.listenManual(coreStatusProvider, (previous, next) {
      if (next == CoreStatus.connected && previous != CoreStatus.connected) {
        _scheduleRefresh();
      }
    });
    ref.listenManual(appVisibleProvider, (previous, visible) {
      if (visible && previous == false) {
        _scheduleRefresh();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Duration get pollInterval => const Duration(seconds: 3);

  @override
  Future<void> poll(PollGuard isCurrent) async {
    if (!mounted ||
        isRouteMoving(context) ||
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        !ref.read(appVisibleProvider) ||
        ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    await ref.read(portForwardStatusControllerProvider.notifier).refresh();
  }

  void _scheduleRefresh() {
    updateWhenRouteSettled(() {
      if (!mounted) {
        return;
      }
      unawaited(
        ref.read(portForwardStatusControllerProvider.notifier).refresh(),
      );
    });
  }

  Future<void> _handleAddOrEdit([PortForward? existing]) async {
    final rules = ref.read(portForwardsProvider);
    final saved = await showPortForwardForm(
      context,
      rule: existing,
      existingRules: rules,
    );
    if (saved == null || !mounted) {
      return;
    }
    final notifier = ref.read(portForwardsProvider.notifier);
    if (existing == null) {
      notifier.add(saved);
    } else {
      notifier.updateRule(saved);
    }
  }

  Future<void> _handleDuplicate(PortForward source) async {
    final rules = ref.read(portForwardsProvider);
    final usedPorts = {for (final item in rules) item.listenPort};
    var candidatePort = source.listenPort < 65535 ? source.listenPort + 1 : 1;
    while (usedPorts.contains(candidatePort) && candidatePort < 65535) {
      candidatePort++;
    }
    final copy = source.copyWith(
      id: uniqueId,
      name: source.name.isEmpty ? '' : '${source.name} (copy)',
      listenPort: candidatePort,
    );
    final saved = await showPortForwardForm(
      context,
      rule: copy,
      existingRules: rules,
      isDuplicate: true,
    );
    if (saved == null || !mounted) {
      return;
    }
    ref.read(portForwardsProvider.notifier).add(saved);
  }

  Future<void> _handleDeleteOne(PortForward rule) async {
    final l10n = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      message: TextSpan(text: l10n.deleteTip(rule.displayTitle)),
      destructive: true,
      confirmText: l10n.delete,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    ref.read(portForwardsProvider.notifier).remove(rule.id);
    if (_selected.contains(rule.id)) {
      setState(() {
        _selected = {..._selected}..remove(rule.id);
      });
    }
  }

  Future<void> _handleDeleteSelected(Set<String> ids) async {
    if (ids.isEmpty) {
      return;
    }
    final l10n = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      message: TextSpan(text: l10n.deleteMultipTip(l10n.portForwarding)),
      destructive: true,
      confirmText: l10n.delete,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    ref.read(portForwardsProvider.notifier).removeIds(ids);
    setState(() {
      _selected = {..._selected}..removeAll(ids);
    });
  }

  Future<void> _handleTestTarget(PortForward rule) async {
    final l10n = context.appLocalizations;
    if (rule.network == PortForwardNetwork.udp) {
      dialogs.showBanner(
        l10n.portForwardTestUdpUnsupported,
        level: BannerLevel.warning,
      );
      return;
    }
    try {
      final result = await ref
          .read(portForwardStatusControllerProvider.notifier)
          .testRule(rule);
      if (result.ok) {
        final proxy = result.resolvedProxy.isEmpty
            ? l10n.portForwardFollowRules
            : result.resolvedProxy;
        dialogs.showBanner(
          l10n.portForwardTestSuccess(
            result.latencyMs.toStringAsFixed(1),
            proxy,
          ),
        );
      } else {
        dialogs.showBanner(
          l10n.portForwardTestFailed(result.error),
          level: BannerLevel.error,
        );
      }
    } catch (error) {
      dialogs.showBanner(
        l10n.portForwardTestFailed(error.toString()),
        level: BannerLevel.error,
      );
    }
  }

  void _toggleSelected(String id) {
    setState(() {
      _selected = {..._selected}..addOrRemove(id);
    });
  }

  void _toggleSelectAll(List<PortForward> visible) {
    final ids = visible.map((item) => item.id).toSet();
    setState(() {
      _selected = _selected.containsAll(ids) ? {} : ids;
    });
  }

  List<PopupMenuItem> _menuItemsFor(PortForward rule) {
    final l10n = context.appLocalizations;
    return [
      copyMenuItem(l10n.portForwardCopyLocal, rule.listenAddress),
      PopupMenuItem(
        glyph: AppGlyphs.speed,
        label: l10n.portForwardTestTarget,
        onPressed: () => unawaited(_handleTestTarget(rule)),
      ),
      PopupMenuItem(
        glyph: AppGlyphs.add,
        label: l10n.duplicate,
        onPressed: () => unawaited(_handleDuplicate(rule)),
      ),
      PopupMenuItem(
        glyph: AppGlyphs.edit,
        label: l10n.edit,
        onPressed: () => unawaited(_handleAddOrEdit(rule)),
      ),
      PopupMenuItem(
        glyph: AppGlyphs.selectAll,
        label: l10n.selectAll,
        onPressed: () => _toggleSelected(rule.id),
      ),
      PopupMenuItem(
        danger: true,
        glyph: AppGlyphs.delete,
        label: l10n.delete,
        onPressed: () => unawaited(_handleDeleteOne(rule)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final rules = ref.watch(portForwardsProvider);
    final statusState = ref.watch(portForwardStatusControllerProvider);
    final safeMode = ref.watch(safeModeProvider);
    final isRunning = ref.watch(isStartProvider);
    final liveSelected = rules
        .map((item) => item.id)
        .where(_selected.contains)
        .toSet();
    final isSelecting = liveSelected.isNotEmpty;
    final isSearching = _query.isNotEmpty;

    final filteredRules = isSearching
        ? rules
              .whereMatches(
                _query,
                (rule) => [
                  rule.name,
                  rule.listenAddress,
                  rule.targetAddress,
                  rule.proxy,
                  rule.network.label,
                ],
              )
              .toList()
        : rules;
    final profileTunnels = statusState.snapshot.profileTunnels;
    final filteredProfileTunnels = isSearching
        ? profileTunnels
              .whereMatches(
                _query,
                (tunnel) => [
                  tunnel.address,
                  tunnel.target,
                  tunnel.proxy,
                  tunnel.network.join('+'),
                ],
              )
              .toList()
        : profileTunnels;

    final visibleSelected = {
      for (final rule in filteredRules)
        if (liveSelected.contains(rule.id)) rule.id,
    };

    return Scaffold(
      title: l10n.portForwarding,
      searchState: AppBarSearchState(
        onSearch: (query) {
          setState(() {
            _query = SearchQuery(query);
          });
        },
      ),
      iconActions: isSelecting
          ? const []
          : [
              IconButtonData(
                glyph: AppGlyphs.refresh,
                tooltip: l10n.refresh,
                isLoading: statusState.syncing,
                onPressed: () => unawaited(
                  ref
                      .read(portForwardStatusControllerProvider.notifier)
                      .refresh(),
                ),
              ),
              IconButtonData(
                glyph: AppGlyphs.add,
                tooltip: l10n.portForwardAdd,
                onPressed: () => unawaited(_handleAddOrEdit()),
              ),
            ],
      selectionActions: isSelecting
          ? [
              IconButtonData(
                glyph: AppGlyphs.delete,
                tooltip: l10n.delete,
                onPressed: visibleSelected.isEmpty
                    ? null
                    : () => unawaited(_handleDeleteSelected(visibleSelected)),
              ),
              IconButtonData(
                glyph: AppGlyphs.selectAll,
                tooltip: l10n.selectAll,
                onPressed: () => _toggleSelectAll(filteredRules),
              ),
            ]
          : const [],
      body: Builder(
        builder: (context) {
          final hasAnyContent =
              filteredRules.isNotEmpty || filteredProfileTunnels.isNotEmpty;
          return NullStatusSwitcher(
            isEmpty: !hasAnyContent && !safeMode && statusState.error == null,
            isSearching: isSearching,
            nullStatus: NullStatus(
              label: l10n.portForwardEmpty,
              illustration: NullStatusIllustration.data,
            ),
            child: Scrollbar(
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
                          if (safeMode)
                            SliverToBoxAdapter(
                              child: ErrorBanner(
                                message: l10n.portForwardSafeModeNotice,
                              ),
                            )
                          else if (statusState.error case final error?)
                            SliverToBoxAdapter(
                              child: ErrorBanner(message: error),
                            )
                          else if (!isRunning &&
                              rules.any((rule) => rule.enable))
                            SliverToBoxAdapter(
                              child: generateSection(
                                items: [
                                  DecorationListItem(
                                    leading: GlyphIcon(
                                      AppGlyphs.info,
                                      color: context.colorScheme.primary,
                                    ),
                                    title: Text(l10n.portForwardStoppedNotice),
                                  ),
                                ],
                              ),
                            ),
                          if (filteredRules.isNotEmpty)
                            generateSliverSection(
                              items: filteredRules,
                              last: filteredProfileTunnels.isEmpty,
                              itemBuilder: (rule) {
                                final status = statusState.statusFor(rule.id);
                                final selected = liveSelected.contains(rule.id);
                                return MemoBuilder(
                                  key: ValueKey(rule.id),
                                  inputs: [
                                    rule,
                                    status,
                                    isSelecting,
                                    selected,
                                    safeMode,
                                    isRunning,
                                  ],
                                  builder: (_) => ContextMenuRegion(
                                    menuItems: isSelecting
                                        ? null
                                        : _menuItemsFor(rule),
                                    child: _PortForwardRuleTile(
                                      rule: rule,
                                      status: status,
                                      isSelecting: isSelecting,
                                      isSelected: selected,
                                      isRunning: isRunning && !safeMode,
                                      onPressed: () {
                                        if (isSelecting) {
                                          _toggleSelected(rule.id);
                                        } else {
                                          unawaited(_handleAddOrEdit(rule));
                                        }
                                      },
                                      onToggle: (value) {
                                        ref
                                            .read(portForwardsProvider.notifier)
                                            .toggle(rule.id, value);
                                      },
                                      onSelect: () => _toggleSelected(rule.id),
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (filteredProfileTunnels.isNotEmpty)
                            generateSliverSection(
                              title: l10n.portForwardProfileTunnels,
                              items: filteredProfileTunnels,
                              last: true,
                              itemBuilder: (tunnel) =>
                                  _ProfileTunnelTile(tunnel: tunnel),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PortForwardRuleTile extends StatelessWidget {
  const _PortForwardRuleTile({
    required this.rule,
    required this.status,
    required this.isSelecting,
    required this.isSelected,
    required this.isRunning,
    required this.onPressed,
    required this.onToggle,
    required this.onSelect,
  });

  final PortForward rule;
  final PortForwardStatus? status;
  final bool isSelecting;
  final bool isSelected;
  final bool isRunning;
  final VoidCallback onPressed;
  final ValueChanged<bool> onToggle;
  final VoidCallback onSelect;

  PortForwardState get _effectiveState {
    if (!rule.enable) {
      return PortForwardState.disabled;
    }
    if (!isRunning) {
      return PortForwardState.stopped;
    }
    return status?.state ?? PortForwardState.stopped;
  }

  RecordTone get _stateTone => switch (_effectiveState) {
    PortForwardState.listening => RecordTone.success,
    PortForwardState.error => RecordTone.error,
    PortForwardState.stopped || PortForwardState.disabled => RecordTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final state = _effectiveState;
    final currentStatus = status;
    final outboundLabel = rule.proxy.isEmpty
        ? l10n.portForwardFollowRules
        : rule.proxy;
    final trafficTotal =
        (currentStatus?.upload ?? 0) + (currentStatus?.download ?? 0);
    final errorText = currentStatus?.error ?? '';

    return DecorationListItem(
      isSelected: isSelected,
      onPressed: onPressed,
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            rule.name.isNotEmpty ? rule.name : rule.listenAddress,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          RecordLabel(label: rule.network.label),
          RecordLabel(label: state.label, tone: _stateTone),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            '${rule.listenAddress} → ${rule.targetAddress}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.listSubtitleStyle.toJetBrainsMono,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(outboundLabel, style: context.listCaptionStyle),
              if (state == PortForwardState.listening &&
                  currentStatus != null) ...[
                Text(
                  l10n.portForwardActiveConns(currentStatus.activeConnections),
                  style: context.listCaptionStyle.toTabular,
                ),
                if (trafficTotal > 0)
                  Text(
                    '↑ ${currentStatus.upload.traffic.show} · ↓ ${currentStatus.download.traffic.show}',
                    style: context.listCaptionStyle.toTabular,
                  ),
              ],
            ],
          ),
          if (state == PortForwardState.error && errorText.isNotEmpty)
            Text(
              errorText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.listCaptionStyle.copyWith(
                color: context.colorScheme.error,
              ),
            ),
        ],
      ),
      trailing: isSelecting
          ? Checkbox(
              value: isSelected,
              isCircle: true,
              onChanged: (_) => onSelect(),
            )
          : Switch(value: rule.enable, onChanged: onToggle),
    );
  }
}

class _ProfileTunnelTile extends StatelessWidget {
  const _ProfileTunnelTile({required this.tunnel});

  final ProfileTunnelInfo tunnel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final protocol = tunnel.network.isEmpty
        ? 'TCP+UDP'
        : tunnel.network.map((item) => item.toUpperCase()).join('+');
    return DecorationListItem(
      onPressed: tunnel.address.isEmpty
          ? null
          : () => dialogs.copy(tunnel.address),
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            '${tunnel.address} → ${tunnel.target}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.subheadline.of(context).toJetBrainsMono,
          ),
          RecordLabel(label: protocol),
        ],
      ),
      subtitle: Text(
        tunnel.proxy.isEmpty ? l10n.portForwardFollowRules : tunnel.proxy,
        style: context.listCaptionStyle,
      ),
    );
  }
}
