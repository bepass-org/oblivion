import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' hide Image;
import 'package:screen_retriever/screen_retriever.dart' show DisplayManager;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart'
    show
        RectangleToRect,
        SizeToNative,
        Window,
        WindowCloseRequestedEvent,
        WindowEvent,
        WindowManager;

import '../../data/models/tunnel_status.dart';

enum ShellIcon { idle, busy, active }

class DesktopShellLabels {
  const DesktopShellLabels({
    required this.show,
    required this.hide,
    required this.quit,
    required this.stageIdle,
    required this.stageBusy,
    required this.stageActive,
  });

  final String show;
  final String hide;
  final String quit;
  final String stageIdle;
  final String stageBusy;
  final String stageActive;
}

class DesktopShell {
  DesktopShell._();

  static final DesktopShell instance = DesktopShell._();

  static const Size windowSize = Size(440, 700);
  static const Size minimumSize = Size(380, 520);

  static bool get isSupported =>
      !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

  Window? _window;
  TrayIcon? _tray;
  Menu? _menu;
  MenuItem? _stateItem;
  MenuItem? _showItem;
  MenuItem? _hideItem;
  MenuItem? _quitItem;
  ShellIcon _icon = ShellIcon.idle;
  DesktopShellLabels? _labels;
  Future<void> Function()? _onQuit;
  bool _quitting = false;
  bool _trayHosted = true;

  void prepareWindow() {
    if (!isSupported || _window != null) return;
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;
    _window = window;

    window.title = 'Oblivion';
    window.minimumSize = minimumSize.toNative();
    window.setSize(Size(windowSize.width, _fittingHeight()).toNative(), false);
    window.center();
    window.addListener(_onWindowEvent);

    WidgetsBinding.instance.addPostFrameCallback((_) => revealWindow());
  }

  double _fittingHeight() {
    try {
      final display = DisplayManager.instance.getPrimary();
      if (display == null) return windowSize.height;
      try {
        final ceiling = display.workArea.toRect().height - 40;
        return math.max(
          minimumSize.height,
          math.min(windowSize.height, ceiling),
        );
      } finally {
        display.dispose();
      }
    } catch (_) {
      return windowSize.height;
    }
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is! WindowCloseRequestedEvent) return;
    if (_quitting || _tray == null || !_trayHosted) return;
    event.request.cancel();
    hideWindow();
  }

  void attachTray({
    required DesktopShellLabels labels,
    required Future<void> Function() onQuit,
  }) {
    if (!isSupported) return;

    _labels = labels;
    _onQuit = onQuit;
    if (Platform.isLinux) unawaited(_checkTrayHost());

    try {
      final tray = _tray ?? _createTray();
      if (tray == null) return;
      _showItem?.label = labels.show;
      _hideItem?.label = labels.hide;
      _quitItem?.label = labels.quit;
      _applyIcon(tray, labels);
    } catch (_) {
      _releaseTray();
    }
  }

  Future<void> _checkTrayHost() async {
    const watcher = 'org.kde.StatusNotifierWatcher';
    try {
      final reply = await Process.run('dbus-send', <String>[
        '--session',
        '--print-reply',
        '--dest=org.freedesktop.DBus',
        '/org/freedesktop/DBus',
        'org.freedesktop.DBus.NameHasOwner',
        'string:$watcher',
      ]);
      if (reply.exitCode == 0) {
        _trayHosted = '${reply.stdout}'.contains('boolean true');
        return;
      }
    } on ProcessException {
      _trayHosted = true;
    }
    try {
      final reply = await Process.run('gdbus', <String>[
        'call',
        '--session',
        '--dest',
        'org.freedesktop.DBus',
        '--object-path',
        '/org/freedesktop/DBus',
        '--method',
        'org.freedesktop.DBus.NameHasOwner',
        watcher,
      ]);
      if (reply.exitCode == 0) {
        _trayHosted = '${reply.stdout}'.contains('true');
      }
    } on ProcessException {
      _trayHosted = true;
    }
  }

  TrayIcon? _createTray() {
    final tray = TrayIcon.create();
    final menu = Menu.create();
    if (tray == null || menu == null) {
      tray?.dispose();
      menu?.dispose();
      return null;
    }

    MenuItem? addItem(void Function()? onClick) {
      final item = MenuItem.createWithLabelAndType('', MenuItemType.normal);
      if (item == null) return null;
      if (onClick != null) {
        item.addListener((event) {
          if (event is MenuItemClickedEvent) onClick();
        });
      }
      menu.addItem(item);
      return item;
    }

    _stateItem = addItem(null)?..isEnabled = false;
    menu.addSeparator();
    _showItem = addItem(revealWindow);
    _hideItem = addItem(hideWindow);
    menu.addSeparator();
    _quitItem = addItem(() => unawaited(quit()));

    tray.setContextMenu(menu);
    tray.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
    tray.addListener((event) {
      if (event is TrayIconClickedEvent) revealWindow();
    });
    tray.setVisible(true);

    _menu = menu;
    _tray = tray;
    return tray;
  }

  void syncStage(TunnelStage stage) {
    final tray = _tray;
    final labels = _labels;
    if (tray == null || labels == null) return;

    final next = switch (stage) {
      TunnelStage.connected => ShellIcon.active,
      TunnelStage.connecting ||
      TunnelStage.validating ||
      TunnelStage.reconnecting ||
      TunnelStage.disconnecting => ShellIcon.busy,
      TunnelStage.disconnected || TunnelStage.failed => ShellIcon.idle,
    };

    if (next == _icon) return;
    _icon = next;
    try {
      _applyIcon(tray, labels);
    } catch (_) {
      _releaseTray();
    }
  }

  void _applyIcon(TrayIcon tray, DesktopShellLabels labels) {
    final extension = Platform.isWindows ? 'ico' : 'png';
    tray.icon = ImageAsset.fromAsset('assets/tray/${_icon.name}.$extension');
    final stage = switch (_icon) {
      ShellIcon.idle => labels.stageIdle,
      ShellIcon.busy => labels.stageBusy,
      ShellIcon.active => labels.stageActive,
    };
    tray.setTooltip('Oblivion · $stage');
    _stateItem?.label = stage;
  }

  void _releaseTray() {
    _tray?.dispose();
    _menu?.dispose();
    _tray = null;
    _menu = null;
    _stateItem = null;
    _showItem = null;
    _hideItem = null;
    _quitItem = null;
  }

  void revealWindow() {
    final window = _window;
    if (window == null) return;
    window.show();
    window.focus();
  }

  void hideWindow() => _window?.hide();

  Future<void> quit() async {
    if (_quitting) return;
    _quitting = true;

    final handler = _onQuit;
    if (handler != null) await handler();

    _releaseTray();

    final window = _window;
    if (window == null) exit(0);
    window.close();
  }
}
