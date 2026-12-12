// Mandatory gate shown before [child] (the real home page) until the device is
// linked via telegram_gate.dart. Same screen on desktop/Android/iOS — plain
// black/white styling, not gated behind kNeon, since this runs before the rest
// of the app's theme decisions matter.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'telegram_gate.dart';

class TelegramGateScreen extends StatefulWidget {
  final Widget child;
  const TelegramGateScreen({super.key, required this.child});

  @override
  State<TelegramGateScreen> createState() => _TelegramGateScreenState();
}

class _TelegramGateScreenState extends State<TelegramGateScreen> {
  bool _linked = telegramGateLinked;
  bool _opening = false;
  String _token = genTelegramLinkToken();
  Timer? _pollTimer;
  Timer? _rotateTimer;

  @override
  void initState() {
    super.initState();
    if (!_linked) {
      _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
      // Each token is single-use (consumed the instant it links), but
      // rotating it even while unused keeps a QR code photographed off the
      // screen, or a deep link left open in Telegram, from staying valid
      // indefinitely.
      _rotateTimer =
          Timer.periodic(const Duration(seconds: 60), (_) => _rotate());
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _rotateTimer?.cancel();
    super.dispose();
  }

  void _rotate() {
    if (!mounted || _linked) return;
    setState(() => _token = genTelegramLinkToken());
  }

  Future<void> _poll() async {
    final ok = await pollTelegramLink(_token).catchError((_) => false);
    if (ok && mounted) {
      _pollTimer?.cancel();
      _rotateTimer?.cancel();
      setState(() => _linked = true);
    }
  }

  Future<void> _openTelegram() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final appLink = Uri.parse(telegramAppDeepLink(_token));
      var opened = await launchUrl(appLink,
          mode: LaunchMode.externalApplication);
      if (!opened) {
        final webLink = Uri.parse(telegramWebDeepLink(_token));
        opened =
            await launchUrl(webLink, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      final webLink = Uri.parse(telegramWebDeepLink(_token));
      await launchUrl(webLink, mode: LaunchMode.externalApplication)
          .catchError((_) => false);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  static const _bg = Color(0xFF050507);
  static const _card = Color(0xFF121214);
  static const _fg = Color(0xFFF2F2F2);
  static const _muted = Color(0xFF9A9A9A);
  static const _border = Color(0x1AFFFFFF);
  static const _ok = Color(0xFF34D399);
  static const _telegram = Color(0xFF229ED9);

  static const _title = TextStyle(
      color: _fg, fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w500);
  static const _body =
      TextStyle(color: _muted, fontSize: 14, height: 20 / 14);
  static const _caption =
      TextStyle(color: _muted, fontSize: 12, height: 16 / 12);

  @override
  Widget build(BuildContext context) {
    if (_linked) return widget.child;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 640 &&
              defaultTargetPlatform == TargetPlatform.windows;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 48)),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 640 : 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Text('Подтвердите, что это вы',
                          textAlign: wide ? TextAlign.start : TextAlign.center,
                          style: _title),
                      const SizedBox(height: 8),
                      Text(
                          'Чтобы защитить PortalDesk от мошенников, один раз '
                          'подтвердите аккаунт через Telegram.',
                          textAlign: wide ? TextAlign.start : TextAlign.center,
                          style: _body),
                      const SizedBox(height: 24),
                      _panel(wide),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _panel(bool wide) {
    final login = Column(
      crossAxisAlignment:
          wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration:
              const BoxDecoration(shape: BoxShape.circle, color: _telegram),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _fg,
              foregroundColor: _bg,
              disabledBackgroundColor: _fg.withOpacity(0.4),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _opening ? null : _openTelegram,
            child: Text(_opening ? 'Открываем…' : 'Войти через Telegram',
                style: const TextStyle(
                    fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
            'Откроется Telegram. Нажмите «Запустить», и вход в приложение '
            'произойдёт сам.',
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: _caption),
      ],
    );
    final qr = Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: QrImageView(
          data: telegramWebDeepLink(_token),
          version: QrVersions.auto,
          size: 144,
          gapless: false,
        ),
      ),
      const SizedBox(height: 12),
      const SizedBox(
        width: 160,
        child: Text('Или наведите камеру телефона. Код действует 60 секунд.',
            textAlign: TextAlign.center, style: _caption),
      ),
    ]);
    final status = Row(
      mainAxisAlignment:
          wide ? MainAxisAlignment.start : MainAxisAlignment.center,
      children: const [
        SizedBox(
            width: 8,
            height: 8,
            child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: _ok))),
        SizedBox(width: 8),
        Text('Ждём подтверждения…', style: _caption),
      ],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: wide
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: login),
                  const SizedBox(width: 24),
                  const VerticalDivider(width: 1, thickness: 1, color: _border),
                  const SizedBox(width: 24),
                  qr,
                ]),
              ),
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1, color: _border),
              const SizedBox(height: 16),
              status,
            ])
          : Column(children: [
              login,
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1, color: _border),
              const SizedBox(height: 24),
              qr,
              const SizedBox(height: 24),
              status,
            ]),
    );
  }
}
