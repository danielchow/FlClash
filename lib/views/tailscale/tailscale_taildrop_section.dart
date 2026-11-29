import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

class TailscaleTaildropSection extends ConsumerStatefulWidget {
  const TailscaleTaildropSection({
    super.key,
    required this.showAndroidStorageSettings,
    required this.onSendFile,
    this.onOpenStorageSettings,
  });

  final bool showAndroidStorageSettings;
  final VoidCallback onSendFile;
  final Future<bool?> Function()? onOpenStorageSettings;

  @override
  ConsumerState<TailscaleTaildropSection> createState() =>
      _TailscaleTaildropSectionState();
}

class _TailscaleTaildropSectionState
    extends ConsumerState<TailscaleTaildropSection> {
  String? _desktopDefaultDir;

  @override
  void initState() {
    super.initState();
    if (!widget.showAndroidStorageSettings && system.isDesktop) {
      unawaited(_loadDesktopDefaultDir());
    }
  }

  Future<void> _loadDesktopDefaultDir() async {
    try {
      final dir = await appPath.desktopDefaultTaildropDirPath;
      if (mounted) {
        setState(() {
          _desktopDefaultDir = dir;
        });
      }
    } catch (_) {
      return;
    }
  }

  Future<void> _openFolder(String folderPath) async {
    try {
      await Directory(folderPath).create(recursive: true);
      final opened = await launchUrl(Uri.directory(folderPath));
      if (!opened) {
        dialogs.showBanner(
          currentAppLocalizations.failedItem(
            currentAppLocalizations.taildropOpenFolder,
            folderPath,
          ),
          level: BannerLevel.error,
        );
      }
    } catch (error) {
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final settings = ref.watch(tailscaleSettingProvider);
    final transfers = ref.watch(taildropTransfersProvider);
    final isRunning = ref.watch(
      tailscaleMeshProvider.select(
        (state) => state.status?.backendState == 'Running',
      ),
    );
    final isDesktop = !widget.showAndroidStorageSettings && system.isDesktop;
    final displayedFolder = isDesktop && _desktopDefaultDir != null
        ? resolveDesktopTaildropDir(
            settings.dropDir,
            _desktopDefaultDir!,
            isWindows: system.isWindows,
          )
        : normalizeTailscaleDropDir(
            settings.dropDir,
            isWindows: isDesktop && system.isWindows,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        generateSection(
          title: 'Taildrop',
          items: [
            ListItem(
              leading: const GlyphIcon(AppGlyphs.upload),
              title: Text(l10n.taildropSendFile),
              trailing: const GlyphIcon(AppGlyphs.chevronForward),
              onTap: isRunning ? widget.onSendFile : null,
            ),
            ListItem.toggle(
              title: Text(l10n.taildropEnable),
              subtitle: Text(l10n.taildropEnableDesc),
              value: settings.taildropEnable,
              onChanged: (value) {
                ref
                    .read(tailscaleSettingProvider.notifier)
                    .update((state) => state.copyWith(taildropEnable: value));
              },
            ),
            ContextMenuRegion(
              menuItems: [
                copyMenuItem(l10n.taildropCopyPath, displayedFolder),
                if (isDesktop)
                  PopupMenuItem(
                    glyph: AppGlyphs.openExternal,
                    label: l10n.taildropOpenFolder,
                    onPressed: () => unawaited(_openFolder(displayedFolder)),
                  ),
              ],
              child: ListItem.input(
                title: Text(l10n.tailscaleTaildropFolder),
                subtitle: Text(displayedFolder),
                dialogTitle: l10n.tailscaleTaildropFolder,
                value: displayedFolder,
                resetValue: isDesktop && _desktopDefaultDir != null
                    ? _desktopDefaultDir!
                    : defaultTailscaleDropDir,
                validator: (value) =>
                    isTailscaleDropDirValid(
                      value ?? '',
                      isWindows: isDesktop && system.isWindows,
                    )
                    ? null
                    : l10n.tailscaleTaildropFolderInvalid,
                onChanged: (String? value) {
                  if (value == null) return;
                  final path = value.trim();
                  final next =
                      path.isEmpty ||
                          (isDesktop &&
                              _desktopDefaultDir != null &&
                              path == _desktopDefaultDir)
                      ? defaultTailscaleDropDir
                      : path;
                  ref
                      .read(tailscaleSettingProvider.notifier)
                      .update((state) => state.copyWith(dropDir: next));
                },
              ),
            ),
            if (widget.showAndroidStorageSettings)
              _TaildropStorageItem(
                onOpenStorageSettings: widget.onOpenStorageSettings,
              ),
          ],
        ),
        if (transfers.isNotEmpty)
          generateSection(
            title: l10n.taildropTransfers,
            items: [
              for (final transfer in transfers)
                _TaildropTransferTile(
                  transfer: transfer,
                  isDesktop: isDesktop,
                  onCancel: () => unawaited(
                    ref
                        .read(taildropTransfersProvider.notifier)
                        .cancelTransfer(transfer.transferId),
                  ),
                  onOpenFolder: (path) => unawaited(_openFolder(path)),
                ),
            ],
          ),
      ],
    );
  }
}

class _TaildropTransferTile extends StatelessWidget {
  const _TaildropTransferTile({
    required this.transfer,
    required this.isDesktop,
    required this.onCancel,
    required this.onOpenFolder,
  });

  final TaildropTransfer transfer;
  final bool isDesktop;
  final VoidCallback onCancel;
  final ValueChanged<String> onOpenFolder;

  RecordTone get _tone => switch (transfer.status) {
    TaildropTransferStatus.done => RecordTone.success,
    TaildropTransferStatus.sending => RecordTone.neutral,
    TaildropTransferStatus.cancelled => RecordTone.warning,
    TaildropTransferStatus.failed => RecordTone.error,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final isSend = transfer.direction == TaildropTransferDirection.send;
    final isSending = transfer.status == TaildropTransferStatus.sending;
    final progress = transfer.totalBytes > 0
        ? (transfer.sentBytes / transfer.totalBytes).clamp(0.0, 1.0)
        : null;
    final sizeText = isSending && transfer.totalBytes > 0
        ? '${transfer.sentBytes.traffic.show} / ${transfer.totalBytes.traffic.show}'
        : transfer.totalBytes.traffic.show;

    final menuItems = <PopupMenuItem>[
      if (transfer.path.isNotEmpty)
        copyMenuItem(l10n.taildropCopyPath, transfer.path),
      if (isDesktop && transfer.path.isNotEmpty)
        PopupMenuItem(
          glyph: AppGlyphs.openExternal,
          label: l10n.taildropOpenFolder,
          onPressed: () => onOpenFolder(p.dirname(transfer.path)),
        ),
    ];

    return ContextMenuRegion(
      menuItems: menuItems.isEmpty ? null : menuItems,
      child: DecorationListItem(
        leading: GlyphIcon(isSend ? AppGlyphs.upload : AppGlyphs.cloudDownload),
        title: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              transfer.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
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
            Text(
              [
                if (transfer.peerName.isNotEmpty) transfer.peerName,
                sizeText,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.listCaptionStyle.toTabular,
            ),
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
        onPressed: transfer.path.isNotEmpty
            ? () => dialogs.copy(transfer.path)
            : null,
      ),
    );
  }
}

class _TaildropStorageItem extends StatelessWidget {
  const _TaildropStorageItem({this.onOpenStorageSettings});

  final Future<bool?> Function()? onOpenStorageSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return ListItem(
      leading: const GlyphIcon(AppGlyphs.cloudDownload),
      title: Text(l10n.tailscaleTaildrop),
      subtitle: Text(l10n.tailscaleTaildropDesc),
      onTap: () async {
        final open =
            onOpenStorageSettings ??
            () => app?.openTaildropStorageSettings() ?? Future.value(false);
        final opened = await open() ?? false;
        if (!opened) {
          dialogs.showBanner(
            l10n.tailscaleTaildropSettingsFailed,
            level: BannerLevel.error,
          );
        }
      },
    );
  }
}
