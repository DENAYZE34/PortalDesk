// A live, cross-window list of currently connected remote sessions, shown
// as a docked panel on the right of the main window while at least one
// session is open. Each remote-desktop sub-window only knows about its own
// tabs (DesktopTabController is scoped per window), so this polls every
// open remote-desktop window's existing kWindowEventGetSessionIdList
// handler (remote_tab_page.dart) over the same DesktopMultiWindow channel
// already used elsewhere, rather than adding a new one.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:get/get.dart';

import '../../common.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../../utils/multi_window_manager.dart';
import '../glass/portal_ui.dart';
import '../../mobile/glass/glass.dart';


class ConnectedDevice {
  final String peerId;
  final String sessionId;
  final int windowId;
  const ConnectedDevice(this.peerId, this.sessionId, this.windowId);
}

class ConnectedDevicesModel {
  ConnectedDevicesModel._();
  static final instance = ConnectedDevicesModel._();

  final devices = <ConnectedDevice>[].obs;

  Future<void> refresh() async {
    final next = <ConnectedDevice>[];
    for (final windowId in RustDeskMultiWindowManager.instance.remoteDesktopWindows) {
      try {
        final res = await DesktopMultiWindow.invokeMethod(
            windowId, kWindowEventGetSessionIdList, '');
        if (res is! String || res.isEmpty) continue;
        for (final entry in res.split(';')) {
          final parts = entry.split(',');
          if (parts.length != 2) continue;
          next.add(ConnectedDevice(parts[0], parts[1], windowId));
        }
      } catch (_) {
        // A window that closed mid-poll just contributes nothing this tick.
      }
    }
    devices.value = next;
  }
}

class ConnectedDevicesPanel extends StatefulWidget {
  const ConnectedDevicesPanel({super.key});

  @override
  State<ConnectedDevicesPanel> createState() => _ConnectedDevicesPanelState();
}

class _ConnectedDevicesPanelState extends State<ConnectedDevicesPanel> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ConnectedDevicesModel.instance.refresh();
    _timer = Timer.periodic(
        const Duration(seconds: 2), (_) => ConnectedDevicesModel.instance.refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final devices = ConnectedDevicesModel.instance.devices;
      if (devices.isEmpty) return const SizedBox.shrink();
      return Container(
        width: 224,
        margin: const EdgeInsets.fromLTRB(P.s8, P.s24, P.s24, P.s24),
        padding: const EdgeInsets.all(P.s16),
        decoration: BoxDecoration(
          color: Glass.surface,
          borderRadius: BorderRadius.circular(P.rCard),
          border: Border.all(color: Glass.edge()),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Подключения · ${devices.length}', style: P.bodyStrong),
            const SizedBox(height: P.s8),
            for (final d in devices) _deviceTile(d),
          ],
        ),
      );
    });
  }

  Widget _deviceTile(ConnectedDevice d) {
    final alias = bind.mainGetPeerOptionSync(id: d.peerId, key: 'alias');
    final label = alias.isNotEmpty ? alias : d.peerId;
    return InkWell(
      onTap: () => windowOnTop(d.windowId),
      borderRadius: BorderRadius.circular(P.rCtl),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: P.s8),
        child: Row(
          children: [
            const StatusDot(color: Glass.ok),
            const SizedBox(width: P.s8),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: P.body),
            ),
          ],
        ),
      ),
    );
  }
}
