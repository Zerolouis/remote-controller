// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Remote Controller contributors

import 'package:flutter/material.dart';
import 'package:remote_controller/data/services/window_chrome_service.dart';
import 'package:remote_controller/domain/models/app_role.dart';
import 'package:remote_controller/domain/models/input_capture_snapshot.dart';
import 'package:remote_controller/domain/models/input_device.dart';
import 'package:remote_controller/domain/models/lan_session.dart';
import 'package:remote_controller/ui/features/home/view_models/home_view_model.dart';

const _background = Color(0xff191713);
const _surface = Color(0xff242019);
const _surfaceLow = Color(0xff1e1b16);
const _border = Color(0xff43382e);
const _muted = Color(0xff9d8f82);
const _text = Color(0xfffff1e6);
const _accent = Color(0xffe5aaa3);
const _accentDark = Color(0xff4a312d);
const _success = Color(0xffb6e43a);
const _warning = Color(0xffe5b743);

enum _HomePage { dashboard, session, client, server, devices, diagnostics }

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.viewModel,
    required this.windowChromeService,
  });

  final HomeViewModel viewModel;
  final WindowChromeService windowChromeService;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  _HomePage _page = _HomePage.dashboard;

  void _open(_HomePage page) {
    if (page == _HomePage.client) {
      widget.viewModel.selectRole(AppRole.client);
    } else if (page == _HomePage.server) {
      widget.viewModel.selectRole(AppRole.server);
    } else if (page == _HomePage.devices) {
      widget.viewModel.refreshInputDevices();
    }
    widget.viewModel.setRealtimeDetailsVisible(
      page == _HomePage.session || page == _HomePage.diagnostics,
    );
    setState(() => _page = page);
  }

  void _returnToDashboard() {
    widget.viewModel.setRealtimeDetailsVisible(false);
    widget.viewModel.clearRole();
    setState(() => _page = _HomePage.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: Border.all(color: _border)),
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final desktop = constraints.maxWidth >= 900;
              final content = ListenableBuilder(
                listenable: widget.viewModel,
                builder: (context, child) => _content(),
              );
              return Column(
                children: [
                  _TitleBar(windowChromeService: widget.windowChromeService),
                  Expanded(
                    child: desktop
                        ? Row(
                            children: [
                              _NavigationRail(
                                selected: _page,
                                onSelected: _open,
                              ),
                              const VerticalDivider(
                                width: 1,
                                thickness: 1,
                                color: _border,
                              ),
                              Expanded(child: content),
                            ],
                          )
                        : Column(
                            children: [
                              _CompactNavigation(
                                selected: _page,
                                onSelected: _open,
                              ),
                              Expanded(child: content),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _content() => switch (_page) {
    _HomePage.dashboard => _DashboardPage(
      viewModel: widget.viewModel,
      onOpen: _open,
    ),
    _HomePage.session => _SessionPage(viewModel: widget.viewModel),
    _HomePage.client => _ClientPage(
      viewModel: widget.viewModel,
      onBack: _returnToDashboard,
    ),
    _HomePage.server => _ServerPage(
      viewModel: widget.viewModel,
      onBack: _returnToDashboard,
    ),
    _HomePage.devices => _DevicesPage(viewModel: widget.viewModel),
    _HomePage.diagnostics => _DiagnosticsPage(viewModel: widget.viewModel),
  };
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.windowChromeService});

  final WindowChromeService windowChromeService;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    decoration: const BoxDecoration(
      color: _surfaceLow,
      border: Border(bottom: BorderSide(color: _border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanStart: (_) => windowChromeService.startDrag(),
            onDoubleTap: windowChromeService.toggleMaximize,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(Icons.gamepad_outlined, color: _accent, size: 19),
                  SizedBox(width: 9),
                  Text(
                    'Remote Controller',
                    style: TextStyle(color: _text, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 14),
                  Text(
                    '可信局域网  ·  手柄桥接',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        _WindowButton(
          key: const Key('window-minimize'),
          icon: Icons.remove,
          onPressed: windowChromeService.minimize,
        ),
        _WindowButton(
          key: const Key('window-maximize'),
          icon: Icons.crop_square,
          onPressed: windowChromeService.toggleMaximize,
        ),
        _WindowButton(
          key: const Key('window-close'),
          icon: Icons.close,
          hoverColor: const Color(0xff5b2824),
          iconColor: _accent,
          onPressed: windowChromeService.close,
        ),
      ],
    ),
  );
}

class _WindowButton extends StatelessWidget {
  const _WindowButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.hoverColor = _accentDark,
    this.iconColor = _muted,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color hoverColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 46,
    height: 40,
    child: IconButton(
      padding: EdgeInsets.zero,
      hoverColor: hoverColor,
      highlightColor: hoverColor,
      splashRadius: 22,
      onPressed: onPressed,
      icon: Icon(icon, size: 17, color: iconColor),
    ),
  );
}

class _NavigationRail extends StatelessWidget {
  const _NavigationRail({required this.selected, required this.onSelected});

  final _HomePage selected;
  final ValueChanged<_HomePage> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    color: _surfaceLow,
    child: Column(
      children: [
        const SizedBox(height: 12),
        for (final item in _navItems)
          _RailItem(
            item: item,
            selected: selected == item.page,
            onTap: () => onSelected(item.page),
          ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Column(
            children: [
              Text('•', style: TextStyle(color: _success, fontSize: 18)),
              Text('v0.4.0', style: TextStyle(color: _muted, fontSize: 9)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RailItem extends StatelessWidget {
  const _RailItem({required this.item, required this.selected, required this.onTap});

  final _NavItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    child: Material(
      color: selected ? _accentDark : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          width: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 22, color: selected ? _accent : _muted),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: TextStyle(
                  color: selected ? _accent : _muted,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CompactNavigation extends StatelessWidget {
  const _CompactNavigation({required this.selected, required this.onSelected});

  final _HomePage selected;
  final ValueChanged<_HomePage> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      children: [
        for (final item in _navItems)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _PillButton(
              icon: item.icon,
              label: item.label,
              selected: selected == item.page,
              onPressed: () => onSelected(item.page),
            ),
          ),
      ],
    ),
  );
}

const _navItems = [
  _NavItemData(_HomePage.dashboard, Icons.speed_outlined, '仪表盘'),
  _NavItemData(_HomePage.session, Icons.link, '连接会话'),
  _NavItemData(_HomePage.client, Icons.sports_esports_outlined, '掌机客户端'),
  _NavItemData(_HomePage.server, Icons.dns_outlined, '电脑服务端'),
  _NavItemData(_HomePage.devices, Icons.memory_outlined, '设备与驱动'),
  _NavItemData(_HomePage.diagnostics, Icons.monitor_heart_outlined, '链路诊断'),
];

class _NavItemData {
  const _NavItemData(this.page, this.icon, this.label);

  final _HomePage page;
  final IconData icon;
  final String label;
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.title,
    required this.subtitle,
    required this.children,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1308),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
                    ),
                  ],
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 28),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({required this.viewModel, required this.onOpen});

  final HomeViewModel viewModel;
  final ValueChanged<_HomePage> onOpen;

  @override
  Widget build(BuildContext context) {
    final coreHealthy = viewModel.coreInfo?.abiVersion == 1;
    final status = viewModel.lanSessionStatus;
    final device = viewModel.inputDevices.firstOrNull;
    return _PageFrame(
      title: '仪表盘',
      subtitle: '系统总览  ·  低频快照',
      trailing: _StatusBadge(
        label: coreHealthy ? '核心已就绪' : '核心异常',
        positive: coreHealthy,
        icon: coreHealthy ? Icons.check_circle_outline : Icons.error_outline,
      ),
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PanelHeader(title: '当前会话', badge: '待命'),
              const Divider(color: _border, height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final summary = Wrap(
                    spacing: 42,
                    runSpacing: 16,
                    children: [
                      _Metric(label: '当前角色', value: viewModel.selectedRole?.title ?? '未选择'),
                      _Metric(label: '连接状态', value: status?.connected == true ? '已连接' : '未连接'),
                      _Metric(
                        label: '对端 IPv4',
                        value: status?.peerAddress.isNotEmpty == true ? status!.peerAddress : '—',
                      ),
                      _Metric(label: '会话持续时间', value: status == null ? '—' : '运行中'),
                    ],
                  );
                  final actions = Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _PrimaryButton(
                        key: const Key('server-role'),
                        icon: Icons.dns_outlined,
                        label: '开始监听',
                        onPressed: () => onOpen(_HomePage.server),
                      ),
                      _SecondaryButton(
                        key: const Key('client-role'),
                        icon: Icons.link,
                        label: '开始连接',
                        onPressed: () => onOpen(_HomePage.client),
                      ),
                    ],
                  );
                  if (constraints.maxWidth >= 920) {
                    return Row(
                      children: [
                        Expanded(child: summary),
                        actions,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [summary, const SizedBox(height: 20), actions],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _AdaptiveColumns(
          minColumnWidth: 300,
          rowHeight: 252,
          children: [
            _Panel(
              key: const Key('dashboard-link-panel'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _PanelHeader(title: '链路状态'),
                  const SizedBox(height: 22),
                  _Sparkline(active: status?.connected == true),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 28,
                    runSpacing: 10,
                    children: [
                      _Metric(label: '发送', value: '${status?.sentPacketCount ?? 0}'),
                      _Metric(label: '接收', value: '${status?.receivedPacketCount ?? 0}'),
                      _Metric(
                        label: '丢弃包',
                        value: '${status?.droppedPacketCount ?? 0}',
                        warning: true,
                      ),
                      const _Metric(label: '输入包速率', value: '低频快照'),
                    ],
                  ),
                ],
              ),
            ),
            const _Panel(
              key: Key('dashboard-security-panel'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PanelHeader(title: '安全状态'),
                  SizedBox(height: 18),
                  _StatusBadge(label: '可信 LAN · 未加密', positive: false, icon: Icons.shield_outlined),
                  SizedBox(height: 14),
                  Text(
                    '不加密，仅 4 位配对码防止误连；仅适用于受信任的家庭或个人局域网。',
                    style: TextStyle(color: _muted, height: 1.55),
                  ),
                ],
              ),
            ),
            _Panel(
              key: const Key('dashboard-device-panel'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PanelHeader(title: '实体手柄', badge: device == null ? '未扫描' : '已连接'),
                  const SizedBox(height: 16),
                  Text(
                    device?.name ?? '尚未选择实体手柄',
                    style: const TextStyle(color: _text, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _Metric(label: '采样频率', value: device == null ? '—' : '≈ 250 Hz'),
                  const SizedBox(height: 10),
                  Text(
                    device?.path ?? '打开“设备与驱动”页面扫描设备',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _AdaptiveColumns(
          minColumnWidth: 400,
          rowHeight: 218,
          children: [
            _VirtualControllerSummary(viewModel: viewModel),
            _SafetySummary(viewModel: viewModel),
          ],
        ),
        const SizedBox(height: 16),
        _FooterStatus(viewModel: viewModel),
      ],
    );
  }
}

class _SessionPage extends StatelessWidget {
  const _SessionPage({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final status = viewModel.lanSessionStatus;
    return _PageFrame(
      title: '连接会话',
      subtitle: viewModel.powerSavingMode ? '活动会话摘要  ·  1 Hz 省电快照' : '活动会话的实时状态  ·  10 Hz 快照',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('省电模式', style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(width: 8),
          Switch(
            key: const Key('power-saving-toggle'),
            value: viewModel.powerSavingMode,
            onChanged: viewModel.setPowerSavingMode,
          ),
          const SizedBox(width: 12),
          _StatusBadge(
            label: status?.connected == true ? '已连接' : '未连接',
            positive: status?.connected == true,
          ),
        ],
      ),
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PanelHeader(title: '会话链路', badge: status?.connected == true ? '已连接' : '待命'),
              const SizedBox(height: 18),
              Wrap(
                spacing: 54,
                runSpacing: 18,
                children: [
                  _Metric(label: '发送包数', value: '${status?.sentPacketCount ?? 0}'),
                  _Metric(label: '接收包数', value: '${status?.receivedPacketCount ?? 0}'),
                  _Metric(label: '丢弃包', value: '${status?.droppedPacketCount ?? 0}', warning: true),
                  _Metric(
                    label: '最新 sequence',
                    value: status == null ? '—' : '#${status.latestSequence}',
                  ),
                  const _Metric(label: '心跳', value: '100 ms', positive: true),
                  const _Metric(label: '输入包速率', value: '低频快照'),
                ],
              ),
              const SizedBox(height: 18),
              _Sparkline(active: status?.connected == true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (viewModel.powerSavingMode)
          const _Panel(
            key: Key('power-saving-details-paused'),
            child: _Notice(
              text: '已暂停渲染原始手柄与震动参数；连接、输入传输和 100 ms 安全看门狗仍在原生后台线程正常运行。',
            ),
          )
        else
          _AdaptiveColumns(
            minColumnWidth: 460,
            children: [
              _RawInputPanel(snapshot: _sessionSnapshot(status)),
              _RumblePanel(status: status),
            ],
          ),
        const SizedBox(height: 16),
        _SafetySummary(viewModel: viewModel),
      ],
    );
  }
}

class _ClientPage extends StatelessWidget {
  const _ClientPage({required this.viewModel, required this.onBack});

  final HomeViewModel viewModel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _PageFrame(
    title: '掌机客户端',
    subtitle: '配置连接目标、配对密钥并选择实体手柄',
    trailing: _BackButton(onPressed: onBack),
    children: [
      _AdaptiveColumns(
        minColumnWidth: 500,
        children: [
          _ClientConnectionPanel(viewModel: viewModel),
          _DevicePanel(viewModel: viewModel, detailed: true),
        ],
      ),
      const SizedBox(height: 16),
      _DiagnosticSummary(viewModel: viewModel),
    ],
  );
}

class _ServerPage extends StatelessWidget {
  const _ServerPage({required this.viewModel, required this.onBack});

  final HomeViewModel viewModel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final status = viewModel.lanSessionStatus;
    return _PageFrame(
      title: '电脑服务端',
      subtitle: '接收可信局域网手柄输入并输出为虚拟 Xbox 360 手柄',
      trailing: _BackButton(onPressed: onBack),
      children: [
        _AdaptiveColumns(
          minColumnWidth: 500,
          children: [
            _ServerPairingPanel(viewModel: viewModel),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PanelHeader(
                    title: '服务会话',
                    badge: viewModel.lanServerActive ? '1 个客户端已连接' : '待命',
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 42,
                    runSpacing: 16,
                    children: [
                      const _Metric(label: '监听端口', value: '26760'),
                      _Metric(
                        label: '掌机 IP',
                        value: status?.peerAddress.isNotEmpty == true ? status!.peerAddress : '—',
                      ),
                      _Metric(
                        label: '心跳状态',
                        value: status?.connected == true ? '正常' : '待命',
                        positive: status?.connected == true,
                      ),
                    ],
                  ),
                  if (status?.connected == true) ...[
                    const SizedBox(height: 16),
                    Text(
                      '已连接 ${status!.peerAddress} · 接收 ${status.receivedPacketCount}',
                      style: const TextStyle(color: _success, fontWeight: FontWeight.w700),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: viewModel.lanServerActive
                        ? _DangerButton(
                            key: const Key('stop-lan-server'),
                            label: '停止服务',
                            onPressed: viewModel.stopLanServer,
                          )
                        : _PrimaryButton(
                            key: const Key('start-lan-server'),
                            icon: Icons.play_arrow,
                            label: '启动监听',
                            onPressed: viewModel.virtualControllerRuntime?.available == true
                                ? viewModel.startLanServer
                                : null,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _AdaptiveColumns(
          minColumnWidth: 500,
          children: [
            _VirtualControllerPanel(viewModel: viewModel),
            _SafetySummary(viewModel: viewModel),
          ],
        ),
        const SizedBox(height: 16),
        _RumblePanel(status: status),
      ],
    );
  }
}

class _DevicesPage extends StatelessWidget {
  const _DevicesPage({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => _PageFrame(
    title: '设备与驱动',
    subtitle: 'SDL 运行时、已发现手柄与 ViGEmBus 驱动状态',
    trailing: _SecondaryButton(
      icon: Icons.refresh,
      label: '重新检测',
      onPressed: () {
        viewModel.refreshVirtualControllerRuntime();
        viewModel.refreshInputDevices();
      },
    ),
    children: [
      _AdaptiveColumns(
        minColumnWidth: 430,
        children: [
          _RuntimePanel(viewModel: viewModel),
          _VirtualControllerPanel(viewModel: viewModel),
        ],
      ),
      const SizedBox(height: 16),
      _DevicePanel(viewModel: viewModel, detailed: false),
      const SizedBox(height: 16),
      const _DriverFlowPanel(),
    ],
  );
}

class _DiagnosticsPage extends StatelessWidget {
  const _DiagnosticsPage({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => _PageFrame(
    title: '链路诊断',
    subtitle: '低频快照  ·  输入采样与传输在原生后台线程完成',
    trailing: _SecondaryButton(icon: Icons.refresh, label: '刷新快照', onPressed: () {}),
    children: [
      _AdaptiveColumns(
        minColumnWidth: 460,
        children: [
          _DiagnosticSummary(viewModel: viewModel),
          _SessionStats(viewModel: viewModel),
        ],
      ),
      const SizedBox(height: 16),
      _AdaptiveColumns(
        minColumnWidth: 560,
        children: [
          _RawInputPanel(
            snapshot:
                viewModel.inputCaptureSnapshot ?? _sessionSnapshot(viewModel.lanSessionStatus),
          ),
          const _DataPolicyPanel(),
        ],
      ),
    ],
  );
}

class _ClientConnectionPanel extends StatelessWidget {
  const _ClientConnectionPanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final devices = viewModel.inputDevices;
    final selected = devices.firstOrNull;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(title: '连接目标', caption: 'TCP 控制 + UDP 状态  ·  端口 26760'),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final address = TextFormField(
                key: const Key('lan-server-address'),
                initialValue: viewModel.serverAddress,
                onChanged: viewModel.setServerAddress,
                decoration: const InputDecoration(
                  labelText: '电脑 IPv4 地址 / 主机名',
                  hintText: '192.168.1.10',
                ),
              );
              final pairing = TextFormField(
                initialValue: viewModel.pairingKey.toString().padLeft(4, '0'),
                onChanged: viewModel.setPairingKey,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '配对密钥'),
              );
              if (constraints.maxWidth > 520) {
                return Row(
                  children: [
                    Expanded(flex: 3, child: address),
                    const SizedBox(width: 14),
                    Expanded(child: pairing),
                  ],
                );
              }
              return Column(children: [address, const SizedBox(height: 14), pairing]);
            },
          ),
          const SizedBox(height: 16),
          if (viewModel.lanSessionStatus?.connected == true) ...[
            Text(
              '已连接 ${viewModel.lanSessionStatus!.peerAddress} · '
              '发送 ${viewModel.lanSessionStatus!.sentPacketCount}',
              style: const TextStyle(color: _success, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (viewModel.lanClientDeviceId != null)
                _DangerButton(
                  key: const Key('stop-lan-client'),
                  label: '断开连接',
                  onPressed: viewModel.stopLanClient,
                )
              else
                _PrimaryButton(
                  key: Key('lan-client-device-${selected?.instanceId ?? 0}'),
                  icon: Icons.link,
                  label: '连接到电脑',
                  onPressed: selected == null ? null : () => viewModel.startLanClient(selected),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const _Notice(text: '可信 LAN · 未加密 · 配对码仅防止误连，不可用于互联网或公共网络'),
        ],
      ),
    );
  }
}

class _ServerPairingPanel extends StatelessWidget {
  const _ServerPairingPanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PanelHeader(title: '配对密钥', badge: '已启用'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _surfaceLow,
            border: Border.all(color: _accentDark),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            (viewModel.serverPairingCode ?? '----').split('').join('   '),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _accent,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: 4,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: _SecondaryButton(
            icon: Icons.refresh,
            label: '更换密钥',
            onPressed: viewModel.regenerateServerPairingCode,
          ),
        ),
      ],
    ),
  );
}

class _DevicePanel extends StatelessWidget {
  const _DevicePanel({required this.viewModel, required this.detailed});

  final HomeViewModel viewModel;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final runtime = viewModel.inputRuntime;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: detailed ? '实体手柄' : '已发现的标准手柄',
            badge: runtime?.available == true ? 'SDL 正常' : 'SDL 不可用',
          ),
          const SizedBox(height: 8),
          Text(
            runtime?.available == true
                ? 'SDL ${runtime!.version} · 原生 250 Hz 采样，界面默认显示 1 Hz 省电快照'
                : (runtime?.error ?? 'SDL 运行时未加载'),
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (viewModel.isLoadingInputDevices)
            const _Notice(text: '正在扫描标准手柄…')
          else if (viewModel.inputDevices.isEmpty)
            _EmptyState(onRefresh: viewModel.refreshInputDevices)
          else
            for (final device in viewModel.inputDevices) ...[
              _DeviceTile(device: device, viewModel: viewModel, detailed: detailed),
              if (device != viewModel.inputDevices.last) const Divider(color: _border),
            ],
          if (viewModel.inputError != null) ...[
            const SizedBox(height: 12),
            Text('${viewModel.inputError}', style: const TextStyle(color: _accent)),
          ],
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device, required this.viewModel, required this.detailed});

  final InputDevice device;
  final HomeViewModel viewModel;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final captureActive = viewModel.capturedDeviceId == device.instanceId;
    final bridgeActive = viewModel.bridgedDeviceId == device.instanceId;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.isRogAllyX ? 'ROG Ally X' : device.name,
                    style: const TextStyle(color: _text, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'VID ${_hex4(device.vendorId)} · PID ${_hex4(device.productId)}',
                    style: const TextStyle(color: _muted, fontFamily: 'MiSans', fontSize: 12),
                  ),
                ],
              ),
              const _StatusBadge(label: '已连接', positive: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            device.path,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const _SmallChip('标准按键'),
              if (device.supportsAnalogTriggers) const _SmallChip('双扳机'),
              const _SmallChip('双摇杆'),
              if (device.supportsRumble) const _SmallChip('震动'),
            ],
          ),
          if (detailed) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                captureActive
                    ? _DangerButton(
                        key: const Key('stop-input-capture'),
                        label: '停止采样',
                        onPressed: viewModel.stopInputCapture,
                      )
                    : _SecondaryButton(
                        key: Key('capture-device-${device.instanceId}'),
                        icon: Icons.monitor_heart_outlined,
                        label: '诊断采样',
                        onPressed: () => viewModel.startInputCapture(device),
                      ),
                bridgeActive
                    ? _DangerButton(
                        key: const Key('stop-local-bridge'),
                        label: '停止本机桥接',
                        onPressed: viewModel.stopLocalBridge,
                      )
                    : _SecondaryButton(
                        key: Key('bridge-device-${device.instanceId}'),
                        icon: Icons.swap_horiz,
                        label: '本机桥接',
                        onPressed: viewModel.virtualControllerRuntime?.available == true
                            ? () => viewModel.startLocalBridge(device)
                            : null,
                      ),
              ],
            ),
          ],
          if (captureActive && viewModel.inputCaptureSnapshot != null) ...[
            const SizedBox(height: 14),
            _RawInputPanel(
              key: const Key('input-capture-status'),
              snapshot: viewModel.inputCaptureSnapshot,
            ),
          ],
          if (bridgeActive && viewModel.localBridgeSnapshot != null) ...[
            const SizedBox(height: 14),
            _LocalBridgeStatus(viewModel: viewModel),
          ],
        ],
      ),
    );
  }
}

class _LocalBridgeStatus extends StatelessWidget {
  const _LocalBridgeStatus({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final snapshot = viewModel.localBridgeSnapshot!;
    return Container(
      key: const Key('local-bridge-status'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _surfaceLow, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本机 SDL → ViGEm · ${snapshot.sampleCount} 个样本',
            style: const TextStyle(color: _text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'LT ${snapshot.leftTrigger} · RT ${snapshot.rightTrigger} · 震动回调 ${snapshot.rumbleCount} 次',
            style: const TextStyle(color: _muted),
          ),
          Text(
            '${snapshot.leftTrigger}',
            style: const TextStyle(color: _text, fontFamily: 'MiSans'),
          ),
          Text(
            '低频 ${snapshot.lowFrequencyMotor} · 高频 ${snapshot.highFrequencyMotor}',
            style: const TextStyle(color: _muted),
          ),
          const SizedBox(height: 8),
          const Text(
            '本机桥接会让实体与虚拟手柄同时可见，仅用于硬件诊断；局域网模式不会在掌机创建虚拟手柄。',
            style: TextStyle(color: _warning, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _VirtualControllerPanel extends StatelessWidget {
  const _VirtualControllerPanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final runtime = viewModel.virtualControllerRuntime;
    final available = runtime?.available == true;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(title: 'ViGEmBus', badge: available ? '可用' : '不可用'),
          const SizedBox(height: 14),
          const Text(
            'ViGEm 虚拟 Xbox 360 后端',
            style: TextStyle(color: _text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            available
                ? 'ViGEmBus 已连接，可创建单个 X360 target 并接收双马达震动。'
                : (runtime?.error ?? 'ViGEmBus 驱动未就绪。'),
            style: const TextStyle(color: _muted, height: 1.45),
          ),
          const SizedBox(height: 12),
          if (!available)
            const Text(
              '安装器下载后会校验固定 SHA-256，再由 Windows UAC 与官方安装界面确认。',
              style: TextStyle(color: _warning, fontSize: 12),
            ),
          if (viewModel.vigemInstallStatus != null) ...[
            const SizedBox(height: 10),
            Text(
              viewModel.vigemInstallStatus!,
              style: const TextStyle(color: _success, fontSize: 12),
            ),
          ],
          if (viewModel.vigemInstallError != null) ...[
            const SizedBox(height: 10),
            Text(
              '${viewModel.vigemInstallError}',
              style: const TextStyle(color: _accent, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _SecondaryButton(
                key: const Key('refresh-vigem-server'),
                icon: Icons.refresh,
                label: '检查驱动',
                onPressed: viewModel.refreshVirtualControllerRuntime,
              ),
              if (!available)
                _PrimaryButton(
                  key: const Key('install-vigem-server'),
                  icon: Icons.download_outlined,
                  label: viewModel.isInstallingVigemBus ? '正在下载…' : '下载并启动官方安装器',
                  onPressed: viewModel.isInstallingVigemBus ? null : viewModel.installVigemBus,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VirtualControllerSummary extends StatelessWidget {
  const _VirtualControllerSummary({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final available = viewModel.virtualControllerRuntime?.available == true;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(title: '虚拟 Xbox 360', badge: available ? '运行中' : '不可用'),
          const SizedBox(height: 16),
          _InlineMetric(
            label: 'ViGEmBus 驱动',
            value: available ? '可用' : '未连接',
            positive: available,
          ),
          const SizedBox(height: 10),
          _InlineMetric(label: '虚拟手柄', value: available ? '就绪 · X360 #1' : '—'),
          const SizedBox(height: 10),
          _InlineMetric(
            label: '双马达震动回传',
            value: available ? '正常' : '—',
            positive: available,
          ),
        ],
      ),
    );
  }
}

class _RuntimePanel extends StatelessWidget {
  const _RuntimePanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final runtime = viewModel.inputRuntime;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(title: '运行时信息'),
          const SizedBox(height: 16),
          _Metric(
            label: 'SDL 3 运行时',
            value: runtime?.version ?? '未加载',
            positive: runtime?.available == true,
          ),
          const SizedBox(height: 10),
          _Metric(
            label: '原生核心 ABI',
            value: viewModel.coreInfo?.abiVersion.toString() ?? '异常',
            positive: viewModel.coreInfo?.abiVersion == 1,
          ),
          const SizedBox(height: 10),
          _Metric(label: '构建信息', value: viewModel.coreInfo?.buildInfo ?? '—'),
          const SizedBox(height: 10),
          const _Metric(label: '构建钩子', value: 'hook/build.dart 已启用'),
        ],
      ),
    );
  }
}

class _DriverFlowPanel extends StatelessWidget {
  const _DriverFlowPanel();

  @override
  Widget build(BuildContext context) => const _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(title: '驱动安装流程', caption: '全程由用户主导，不静默修改系统'),
        SizedBox(height: 22),
        Wrap(
          spacing: 22,
          runSpacing: 18,
          children: [
            _FlowStep('01', '检查驱动', '探测 ViGEmBus 状态'),
            _FlowStep('02', '用户点击下载', '获取官方安装包'),
            _FlowStep('03', 'SHA-256 校验', '校验失败即中止'),
            _FlowStep('04', 'UAC 官方安装器', 'Windows 弹窗确认'),
            _FlowStep('05', '重新检测', '确认虚拟总线可用'),
          ],
        ),
        SizedBox(height: 18),
        _Notice(text: '不自动安装驱动 · 不捆绑驱动 · 不修改系统输入隐藏设置'),
      ],
    ),
  );
}

class _FlowStep extends StatelessWidget {
  const _FlowStep(this.number, this.title, this.subtitle);
  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 200,
    child: Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: _accentDark,
          child: Text(number, style: const TextStyle(color: _accent, fontSize: 11)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 12),
              ),
              Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DiagnosticSummary extends StatelessWidget {
  const _DiagnosticSummary({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final diagnostic = viewModel.diagnostic;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(title: '本机自检'),
          const SizedBox(height: 12),
          const Text('SDL → ViGEm 本机环回，验证采样、虚拟手柄提交与震动回路。', style: TextStyle(color: _muted)),
          const SizedBox(height: 14),
          Text(
            diagnostic == null
                ? '尚未运行'
                : '自检通过 · ${diagnostic.elapsedMilliseconds} ms · ${diagnostic.acceptedStateCount} 个状态 · ${diagnostic.neutralizationCount} 次安全归零',
            style: TextStyle(
              color: diagnostic == null ? _muted : _success,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (viewModel.diagnosticError != null) ...[
            const SizedBox(height: 8),
            Text('${viewModel.diagnosticError}', style: const TextStyle(color: _accent)),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: _PrimaryButton(
              key: const Key('run-loopback-diagnostic'),
              icon: Icons.play_arrow,
              label: viewModel.isRunningDiagnostic ? '正在自检…' : '运行自检',
              onPressed: viewModel.isRunningDiagnostic ? null : viewModel.runLoopbackDiagnostic,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionStats extends StatelessWidget {
  const _SessionStats({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final status = viewModel.lanSessionStatus;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(title: '局域网会话统计'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 44,
            runSpacing: 18,
            children: [
              _Metric(label: '发送包', value: '${status?.sentPacketCount ?? 0}'),
              _Metric(label: '接收包', value: '${status?.receivedPacketCount ?? 0}'),
              _Metric(label: '丢弃包', value: '${status?.droppedPacketCount ?? 0}', warning: true),
              _Metric(label: 'sequence', value: status == null ? '—' : '#${status.latestSequence}'),
              _Metric(label: '归零次数', value: '${status?.neutralizationCount ?? 0}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SafetySummary extends StatelessWidget {
  const _SafetySummary({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final status = viewModel.lanSessionStatus;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(title: '安全释放', badge: status?.connected == true ? '看门狗运行中' : '待命'),
          const SizedBox(height: 16),
          const _InlineMetric(label: '输入看门狗', value: '100 ms'),
          const SizedBox(height: 10),
          _InlineMetric(label: '最近归零次数', value: '${status?.neutralizationCount ?? 0}'),
          const SizedBox(height: 10),
          _InlineMetric(
            label: '最后一次归零原因',
            value: status == null ? '—' : '心跳超时',
            warning: status != null,
          ),
          const SizedBox(height: 16),
          const Text(
            '断线、心跳超时、停止或异常时，自动释放全部按键并将虚拟手柄归零。',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RumblePanel extends StatelessWidget {
  const _RumblePanel({required this.status});

  final LanSessionStatus? status;

  @override
  Widget build(BuildContext context) {
    final low = (status?.lowFrequencyMotor ?? 0) / 65535;
    final high = (status?.highFrequencyMotor ?? 0) / 65535;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(title: '震动回传', badge: status?.rumbleCount != null ? '回传中' : '待命'),
          const SizedBox(height: 18),
          _ProgressMetric(label: '左马达', value: low),
          const SizedBox(height: 14),
          _ProgressMetric(label: '右马达', value: high),
          const SizedBox(height: 18),
          _Metric(label: '回调次数', value: '${status?.rumbleCount ?? 0}'),
          const SizedBox(height: 10),
          _Metric(
            label: '反馈通道',
            value: status?.connected == true ? 'TCP · 已连接' : '待命',
            positive: status?.connected == true,
          ),
        ],
      ),
    );
  }
}

class _RawInputPanel extends StatelessWidget {
  const _RawInputPanel({super.key, required this.snapshot});

  final InputCaptureSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final s = snapshot;
    return _Panel(
      nested: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(title: '手柄原始输入诊断', caption: s == null ? '等待采样' : '${s.sampleCount} 个原生样本'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: _surfaceLow, borderRadius: BorderRadius.circular(10)),
            child: Text(
              s == null
                  ? 'buttons  —\ntriggers —\nsticks   —\nsamples  —'
                  : 'buttons  0x${s.buttonFlags.toRadixString(16).padLeft(4, '0')}\ntriggers LT ${s.leftTrigger}   RT ${s.rightTrigger}\nsticks   LX ${s.leftStickX}   LY ${s.leftStickY}   RX ${s.rightStickX}   RY ${s.rightStickY}\nsamples  ${s.sampleCount}/s',
              style: const TextStyle(
                color: _accent,
                fontFamily: 'MiSans',
                height: 1.6,
                fontSize: 12,
              ),
            ),
          ),
          if (s != null) ...[
            const SizedBox(height: 12),
            Text(
              '${s.leftTrigger}',
              style: const TextStyle(color: _text, fontFamily: 'MiSans'),
            ),
            Text(
              'LT 0..${s.leftTriggerMax} · RT 0..${s.rightTriggerMax}',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            Text(
              'LX ${s.leftStickXMin}..${s.leftStickXMax} · LY ${s.leftStickYMin}..${s.leftStickYMax}',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _DataPolicyPanel extends StatelessWidget {
  const _DataPolicyPanel();

  @override
  Widget build(BuildContext context) => const _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PanelHeader(title: '数据处理说明'),
        SizedBox(height: 16),
        _Notice(text: '无应用层处理：无死区、无响应曲线、无平滑；Y 轴仅做坐标方向转换，其余原样透传。'),
        SizedBox(height: 12),
        _Notice(text: '低频快照显示：UI 仅显示低频快照；输入采样、网络传输与虚拟手柄提交均在原生后台线程完成，不经过 Flutter UI 线程。'),
      ],
    ),
  );
}

class _FooterStatus extends StatelessWidget {
  const _FooterStatus({required this.viewModel});
  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Row(
      children: [
        const Icon(Icons.wifi, size: 16, color: _muted),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'TCP / UDP 26760   ·   单客户端 · 单实体手柄 · 单虚拟 Xbox 360   ·   不支持音视频/远程桌面/键鼠',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
        ),
        const Text('界面字体 MiSans', style: TextStyle(color: _muted, fontSize: 10)),
        const SizedBox(width: 14),
        _StatusBadge(
          label: viewModel.coreInfo?.abiVersion == 1 ? '原生 ABI 正常' : '原生 ABI 异常',
          positive: viewModel.coreInfo?.abiVersion == 1,
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child, this.nested = false});
  final Widget child;
  final bool nested;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(nested ? 14 : 20),
    decoration: BoxDecoration(
      color: nested ? _surfaceLow : _surface,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, this.badge, this.caption});
  final String title;
  final String? badge;
  final String? caption;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      if (caption != null) Text(caption!, style: const TextStyle(color: _muted, fontSize: 11)),
      if (badge != null) ...[
        const SizedBox(width: 10),
        _StatusBadge(
          label: badge!,
          positive: !badge!.contains('不可') && !badge!.contains('待命') && !badge!.contains('未'),
        ),
      ],
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.positive = false,
    this.warning = false,
  });
  final String label;
  final String value;
  final bool positive;
  final bool warning;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
      const SizedBox(height: 5),
      Text(
        value,
        style: TextStyle(
          color: positive
              ? _success
              : warning
              ? _warning
              : _text,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFamily: 'MiSans',
        ),
      ),
    ],
  );
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric({
    required this.label,
    required this.value,
    this.positive = false,
    this.warning = false,
  });

  final String label;
  final String value;
  final bool positive;
  final bool warning;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
      ),
      Text(
        value,
        textAlign: TextAlign.end,
        style: TextStyle(
          color: positive
              ? _success
              : warning
              ? _warning
              : _text,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: 'MiSans',
        ),
      ),
    ],
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.positive, this.icon});
  final String label;
  final bool positive;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: positive ? const Color(0xff35451b) : _surfaceLow,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: positive ? _success : _warning),
          const SizedBox(width: 6),
        ] else ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: positive ? _success : _muted, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: TextStyle(
            color: positive ? _success : _muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _AdaptiveColumns extends StatelessWidget {
  const _AdaptiveColumns({
    required this.children,
    required this.minColumnWidth,
    this.rowHeight,
  });
  final List<Widget> children;
  final double minColumnWidth;
  final double? rowHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / minColumnWidth).floor().clamp(1, children.length);
      if (columns == 1) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i != children.length - 1) const SizedBox(height: 16),
            ],
          ],
        );
      }
      const gap = 16.0;
      final columnWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children)
            SizedBox(width: columnWidth, height: rowHeight, child: child),
        ],
      );
    },
  );
}

class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 62,
    child: CustomPaint(painter: _SparklinePainter(active: active)),
  );
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.active});
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final points = active
        ? const [
            0.78,
            0.38,
            0.58,
            0.28,
            0.52,
            0.18,
            0.44,
            0.68,
            0.34,
            0.14,
            0.54,
            0.30,
            0.62,
            0.34,
            0.46,
            0.22,
          ]
        : const [0.62, 0.54, 0.58, 0.50, 0.56, 0.52, 0.59, 0.51, 0.55, 0.53];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = Offset(size.width * i / (points.length - 1), size.height * points[i]);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.active != active;
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 58,
        child: Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 7,
            backgroundColor: _surfaceLow,
            color: _accent,
          ),
        ),
      ),
      SizedBox(
        width: 54,
        child: Text(
          '${(value * 100).round()}%',
          textAlign: TextAlign.end,
          style: const TextStyle(color: _text, fontFamily: 'MiSans'),
        ),
      ),
    ],
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xff2b2416),
      border: Border.all(color: const Color(0xff55451c)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.shield_outlined, color: _warning, size: 17),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text, style: const TextStyle(color: _warning, fontSize: 11, height: 1.45)),
        ),
      ],
    ),
  );
}

class _SmallChip extends StatelessWidget {
  const _SmallChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: _surfaceLow, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Row(
      children: [
        const Expanded(
          child: Text('尚未发现标准手柄。', style: TextStyle(color: _muted)),
        ),
        _SecondaryButton(icon: Icons.refresh, label: '重新扫描', onPressed: onRefresh),
      ],
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      FilledButton.icon(onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label));
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label));
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(backgroundColor: _accentDark, foregroundColor: _accent),
    onPressed: onPressed,
    icon: const Icon(Icons.stop_outlined, size: 18),
    label: Text(label),
  );
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    style: FilledButton.styleFrom(
      backgroundColor: selected ? _accentDark : _surface,
      foregroundColor: selected ? _accent : _muted,
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 17),
    label: Text(label),
  );
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _SecondaryButton(
    key: const Key('back-to-roles'),
    icon: Icons.arrow_back,
    label: '返回仪表盘',
    onPressed: onPressed,
  );
}

InputCaptureSnapshot? _sessionSnapshot(LanSessionStatus? status) {
  if (status == null) return null;
  return InputCaptureSnapshot(
    state: status.state,
    sampleCount: status.latestSequence,
    buttonFlags: status.buttonFlags,
    leftTrigger: status.leftTrigger,
    rightTrigger: status.rightTrigger,
    leftStickX: status.leftStickX,
    leftStickY: status.leftStickY,
    rightStickX: status.rightStickX,
    rightStickY: status.rightStickY,
    observedButtonFlags: status.buttonFlags,
    leftTriggerMax: 65535,
    rightTriggerMax: 65535,
    leftStickXMin: -32768,
    leftStickXMax: 32767,
    leftStickYMin: -32768,
    leftStickYMax: 32767,
    rightStickXMin: -32768,
    rightStickXMax: 32767,
    rightStickYMin: -32768,
    rightStickYMax: 32767,
  );
}

String _hex4(int value) => value.toRadixString(16).padLeft(4, '0').toUpperCase();

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
