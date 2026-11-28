import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef _TailscaleUpdate<T> =
    TailscaleProps Function(TailscaleProps state, T value);

ConfigWriter<T> _tailscaleWriter<T>(_TailscaleUpdate<T> update) {
  return (ref, value) => ref
      .read(tailscaleSettingProvider.notifier)
      .update((state) => update(state, value));
}

class TailscaleView extends StatelessWidget {
  const TailscaleView({
    super.key,
    this.showTaildrop,
    this.onOpenStorageSettings,
  });

  final bool? showTaildrop;
  final Future<bool?> Function()? onOpenStorageSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final taildropVisible = showTaildrop ?? system.isAndroid;
    return BaseScaffold(
      title: l10n.tailscale,
      body: ListView(
        padding: context.listInsets.page().copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: [
          generateSection(
            items: const [
              _EnableItem(),
              _AuthKeyItem(),
              _HostnameItem(),
              _EphemeralItem(),
              _RoutesItem(),
            ],
            last: !taildropVisible,
          ),
          if (taildropVisible)
            generateSection(
              title: 'Taildrop',
              items: [
                const _TaildropFolderItem(),
                _TaildropStorageItem(
                  onOpenStorageSettings: onOpenStorageSettings,
                ),
              ],
              last: true,
            ),
        ],
      ),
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

class _TaildropFolderItem extends ConsumerWidget {
  const _TaildropFolderItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final dropDir = ref.watch(
      tailscaleSettingProvider.select((state) => state.dropDir),
    );
    final currentDir = normalizeTailscaleDropDir(dropDir);
    return ListItem.input(
      title: Text(l10n.tailscaleTaildropFolder),
      subtitle: Text(currentDir),
      dialogTitle: l10n.tailscaleTaildropFolder,
      value: currentDir,
      resetValue: defaultTailscaleDropDir,
      validator: (value) => isTailscaleDropDirValid(value ?? '')
          ? null
          : l10n.tailscaleTaildropFolderInvalid,
      onChanged: (String? value) {
        if (value == null) return;
        final path = value.trim();
        ref
            .read(tailscaleSettingProvider.notifier)
            .update(
              (state) => state.copyWith(
                dropDir: path.isEmpty ? defaultTailscaleDropDir : path,
              ),
            );
      },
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
