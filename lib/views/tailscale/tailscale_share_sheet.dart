import 'dart:async';
import 'dart:collection';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const _maxPreviewFiles = 5;

class TaildropShareCoordinator {
  final _pending = Queue<SharedTaildropBatch>();
  var _showing = false;
  var _disposed = false;

  void enqueue(SharedTaildropBatch batch) {
    if (_disposed) {
      unawaited(cleanupSharedTaildropFiles(batch.files));
      return;
    }
    if (batch.files.isEmpty) {
      if (batch.skipped > 0) {
        dialogs.showBanner(
          currentAppLocalizations.taildropShareReadFailed,
          level: BannerLevel.error,
        );
      }
      return;
    }
    _pending.add(batch);
    unawaited(_drain());
  }

  Future<void> _drain() async {
    if (_showing) {
      return;
    }
    _showing = true;
    try {
      while (_pending.isNotEmpty && !_disposed) {
        final batch = _pending.removeFirst();
        final navContext = globalState.navigatorKey.currentContext;
        if (navContext == null || !navContext.mounted) {
          unawaited(cleanupSharedTaildropFiles(batch.files));
          continue;
        }
        await showNestedSheet<void>(
          navContext,
          builder: (_) => TaildropShareSheet(batch: batch),
        );
      }
    } finally {
      _showing = false;
    }
  }

  void dispose() {
    _disposed = true;
    for (final batch in _pending) {
      unawaited(cleanupSharedTaildropFiles(batch.files));
    }
    _pending.clear();
  }
}

class TaildropShareSheet extends ConsumerStatefulWidget {
  const TaildropShareSheet({
    super.key,
    required this.batch,
    this.pollInterval = const Duration(seconds: 2),
  });

  final SharedTaildropBatch batch;
  final Duration pollInterval;

  @override
  ConsumerState<TaildropShareSheet> createState() => _TaildropShareSheetState();
}

class _TaildropShareSheetState extends ConsumerState<TaildropShareSheet> {
  late final ScrollController _scrollController;
  Timer? _pollTimer;
  var _sendStarted = false;
  var _staging = false;
  String? _stageError;
  List<String> _transferIds = const [];
  TailscalePeer? _selectedPeer;

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _refreshStatus(silent: false);
    });
    if (widget.pollInterval > Duration.zero) {
      _pollTimer = Timer.periodic(widget.pollInterval, (_) {
        if (!mounted || _sendStarted) {
          return;
        }
        _refreshStatus(silent: true);
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _scrollController.dispose();
    if (!_sendStarted) {
      unawaited(cleanupSharedTaildropFiles(widget.batch.files));
    }
    super.dispose();
  }

  void _refreshStatus({required bool silent}) {
    if (ref.read(safeModeProvider) ||
        ref.read(coreStatusProvider) != CoreStatus.connected ||
        !ref.read(tailscaleSettingProvider).enable) {
      return;
    }
    unawaited(ref.read(tailscaleMeshProvider.notifier).refresh(silent: silent));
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

  void _handleEnableTailscale() {
    ref
        .read(tailscaleSettingProvider.notifier)
        .update((state) => state.copyWith(enable: true));
    _refreshStatus(silent: false);
  }

  void _handleSelectPeer(TailscalePeer peer) {
    if (_sendStarted) {
      return;
    }
    _pollTimer?.cancel();
    setState(() {
      _sendStarted = true;
      _staging = true;
      _stageError = null;
      _selectedPeer = peer;
    });
    unawaited(
      ref
          .read(taildropTransfersProvider.notifier)
          .sendLocalFiles(
            peer: peer,
            files: widget.batch.files,
            onQueued: (ids) {
              if (!mounted) {
                return;
              }
              setState(() {
                _transferIds = ids;
                _staging = false;
              });
            },
          )
          .then((ids) {
            if (!mounted) {
              return;
            }
            if (_staging) {
              setState(() {
                _transferIds = ids;
                _staging = false;
              });
            }
          })
          .catchError((Object error) {
            if (!mounted) {
              return;
            }
            setState(() {
              _staging = false;
              _stageError = error.toString();
            });
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final safeMode = ref.watch(safeModeProvider);
    final settings = ref.watch(tailscaleSettingProvider);
    final coreConnected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final meshState = ref.watch(tailscaleMeshProvider);
    final status = meshState.status;
    final allTransfers = ref.watch(taildropTransfersProvider);

    final trackedTransfers = _transferIds.isEmpty
        ? const <TaildropTransfer>[]
        : [
            for (final id in _transferIds)
              for (final transfer in allTransfers)
                if (transfer.transferId == id) transfer,
          ];
    final allFinished =
        _sendStarted &&
        !_staging &&
        (_stageError != null ||
            (trackedTransfers.isNotEmpty &&
                trackedTransfers.every(
                  (item) => item.status != TaildropTransferStatus.sending,
                )));

    return Scaffold(
      title: l10n.taildropShareTitle,
      iconActions: [
        if (!_sendStarted && !safeMode && settings.enable)
          IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: l10n.refresh,
            isLoading: meshState.loading,
            onPressed: () => _refreshStatus(silent: false),
          ),
      ],
      body: Builder(
        builder: (context) => Scrollbar(
          controller: _scrollController,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: context.listInsets.page().copyWith(
                  top: context.sectionsTopPadding,
                  bottom: 16 + context.bottomInset,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _SharedFilesSection(batch: widget.batch),
                    ),
                    if (safeMode)
                      SliverToBoxAdapter(
                        child: ErrorBanner(message: l10n.taildropShareSafeMode),
                      )
                    else if (_sendStarted)
                      SliverToBoxAdapter(
                        child: _ShareProgressSection(
                          peer: _selectedPeer,
                          staging: _staging,
                          stageError: _stageError,
                          transfers: trackedTransfers,
                          allFinished: allFinished,
                          onCancel: (id) => unawaited(
                            ref
                                .read(taildropTransfersProvider.notifier)
                                .cancelTransfer(id),
                          ),
                          onDone: () => Navigator.of(context).pop(),
                        ),
                      )
                    else
                      SliverToBoxAdapter(
                        child: _PeerSelectionSection(
                          tailscaleEnabled: settings.enable,
                          coreConnected: coreConnected,
                          meshState: meshState,
                          status: status,
                          onEnableTailscale: _handleEnableTailscale,
                          onSignIn: () => unawaited(_handleSignIn()),
                          onSelectPeer: _handleSelectPeer,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharedFilesSection extends StatelessWidget {
  const _SharedFilesSection({required this.batch});

  final SharedTaildropBatch batch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final files = batch.files;
    final visible = files.take(_maxPreviewFiles).toList();
    final extraCount = files.length - visible.length;
    final title = files.length == 1
        ? l10n.file
        : l10n.taildropShareFilesSummary(
            files.length,
            batch.totalBytes.traffic.show,
          );

    return generateSection(
      title: title,
      items: [
        for (final file in visible)
          DecorationListItem(
            leading: const GlyphIcon(AppGlyphs.upload),
            title: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              file.size.traffic.show,
              style: context.listCaptionStyle.toTabular,
            ),
          ),
        if (extraCount > 0)
          DecorationListItem(
            title: Text(
              l10n.taildropShareMoreFiles(extraCount),
              style: context.listSubtitleStyle,
            ),
          ),
        if (batch.skipped > 0)
          DecorationListItem(
            leading: GlyphIcon(
              AppGlyphs.warning,
              color: context.colorScheme.warning,
            ),
            title: Text(
              l10n.taildropShareSkippedFiles(batch.skipped),
              style: context.listSubtitleStyle,
            ),
          ),
      ],
    );
  }
}

class _PeerSelectionSection extends StatelessWidget {
  const _PeerSelectionSection({
    required this.tailscaleEnabled,
    required this.coreConnected,
    required this.meshState,
    required this.status,
    required this.onEnableTailscale,
    required this.onSignIn,
    required this.onSelectPeer,
  });

  final bool tailscaleEnabled;
  final bool coreConnected;
  final TailscaleMeshState meshState;
  final TailscaleStatus? status;
  final VoidCallback onEnableTailscale;
  final VoidCallback onSignIn;
  final ValueChanged<TailscalePeer> onSelectPeer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final current = status;
    final configured = tailscaleEnabled || (current?.configured ?? false);

    if (!configured) {
      return generateSection(
        title: l10n.taildropSelectPeer,
        last: true,
        items: [
          DecorationListItem(
            title: Text(l10n.tailscaleNotConfigured),
            subtitle: Text(l10n.taildropShareTailscaleDisabled),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: onEnableTailscale,
                child: Text(l10n.tailscaleEnable),
              ),
            ),
          ),
        ],
      );
    }

    if (meshState.error case final error?) {
      return ErrorBanner(message: error);
    }

    final backendState = current?.backendState ?? 'Starting';
    final needsLogin =
        backendState == 'NeedsLogin' ||
        (backendState != 'Running' &&
            current != null &&
            current.authUrl.isNotEmpty);

    if (needsLogin) {
      return generateSection(
        title: l10n.taildropSelectPeer,
        last: true,
        items: [
          DecorationListItem(title: Text(l10n.tailscaleNeedsLogin)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: meshState.startingLogin ? null : onSignIn,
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
        ],
      );
    }

    if (!coreConnected ||
        current == null ||
        backendState == 'Starting' ||
        backendState == 'NoState') {
      return generateSection(
        title: l10n.taildropSelectPeer,
        last: true,
        items: [
          DecorationListItem(
            leading: const ActivityIndicator(size: 18),
            title: Text(l10n.starting),
          ),
        ],
      );
    }

    if (backendState == 'Error') {
      final errText = current.health.isNotEmpty
          ? current.health.join('\n')
          : l10n.error;
      return ErrorBanner(message: errText);
    }

    final eligible = [
      for (final peer in current.peers)
        if (peer.online && peer.canReceiveFiles) peer,
    ];

    if (eligible.isEmpty) {
      return generateSection(
        title: l10n.taildropSelectPeer,
        last: true,
        items: [
          DecorationListItem(
            title: Text(
              l10n.taildropNoTargets,
              style: context.listSubtitleStyle,
            ),
          ),
        ],
      );
    }

    return generateSection(
      title: l10n.taildropSelectPeer,
      last: true,
      items: [
        for (final peer in eligible)
          _SharePeerTile(peer: peer, onTap: () => onSelectPeer(peer)),
      ],
    );
  }
}

class _SharePeerTile extends StatelessWidget {
  const _SharePeerTile({required this.peer, required this.onTap});

  final TailscalePeer peer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final pathLabel = peer.isDirect
        ? 'Direct'
        : peer.relay.isNotEmpty
        ? l10n.tailscaleRelay(peer.relay.toUpperCase())
        : l10n.online;
    final pathTone = peer.isDirect ? RecordTone.success : RecordTone.warning;

    return DecorationListItem(
      onPressed: onTap,
      leading: Container(
        width: 10,
        height: 10,
        decoration: ShapeDecoration(
          color: context.colorScheme.success,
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
        ],
      ),
      trailing: const GlyphIcon(AppGlyphs.upload),
    );
  }
}

class _ShareProgressSection extends StatelessWidget {
  const _ShareProgressSection({
    required this.peer,
    required this.staging,
    required this.stageError,
    required this.transfers,
    required this.allFinished,
    required this.onCancel,
    required this.onDone,
  });

  final TailscalePeer? peer;
  final bool staging;
  final String? stageError;
  final List<TaildropTransfer> transfers;
  final bool allFinished;
  final ValueChanged<String> onCancel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stageError case final error?)
          ErrorBanner(message: error)
        else
          generateSection(
            title: peer?.displayName ?? l10n.taildropTransfers,
            last: !allFinished,
            items: [
              if (staging && transfers.isEmpty)
                DecorationListItem(
                  leading: const ActivityIndicator(size: 18),
                  title: Text(l10n.taildropSending),
                ),
              for (final transfer in transfers)
                _ShareTransferRow(
                  transfer: transfer,
                  onCancel: () => onCancel(transfer.transferId),
                ),
            ],
          ),
        if (allFinished)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(onPressed: onDone, child: Text(l10n.done)),
            ),
          ),
      ],
    );
  }
}

class _ShareTransferRow extends StatelessWidget {
  const _ShareTransferRow({required this.transfer, required this.onCancel});

  final TaildropTransfer transfer;
  final VoidCallback onCancel;

  RecordTone get _tone => switch (transfer.status) {
    TaildropTransferStatus.done => RecordTone.success,
    TaildropTransferStatus.sending => RecordTone.neutral,
    TaildropTransferStatus.cancelled => RecordTone.warning,
    TaildropTransferStatus.failed => RecordTone.error,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final isSending = transfer.status == TaildropTransferStatus.sending;
    final progress = transfer.totalBytes > 0
        ? (transfer.sentBytes / transfer.totalBytes).clamp(0.0, 1.0)
        : null;
    final sizeText = isSending && transfer.totalBytes > 0
        ? '${transfer.sentBytes.traffic.show} / ${transfer.totalBytes.traffic.show}'
        : transfer.totalBytes.traffic.show;

    return DecorationListItem(
      leading: const GlyphIcon(AppGlyphs.upload),
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(transfer.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
          RecordLabel(
            label: transfer.status.label(direction: transfer.direction),
            tone: _tone,
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(sizeText, style: context.listCaptionStyle.toTabular),
          if (isSending)
            LinearProgressIndicator(
              minHeight: 4,
              value: progress,
              backgroundColor: context.colorScheme.primary.opacity15,
            ),
          if (transfer.error.isNotEmpty)
            Text(
              transfer.error,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.listCaptionStyle.copyWith(
                color: context.colorScheme.error,
              ),
            ),
        ],
      ),
      trailing: isSending
          ? IconButton(
              tooltip: l10n.cancel,
              onPressed: onCancel,
              icon: const GlyphIcon(AppGlyphs.close),
            )
          : null,
    );
  }
}
