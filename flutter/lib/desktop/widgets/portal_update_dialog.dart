// Centered, backdrop-blurred "update available" card for Windows/desktop,
// shown once per new version on top of the existing update machinery
// (Rust-side do_check_software_update -> stateGlobal.updateUrl, and the
// existing handleUpdate() downloader in update_progress.dart). This file
// only adds the attention-grabbing presentation; it does not change how
// updates are detected or installed.
//
// Styled to match the app's actual chrome (flat dark cards, solid white
// pill buttons - see connection_page.dart's "Подключиться" button), not
// the separate Neon gradient palette.
import 'dart:convert';

import 'package:flutter/material.dart' hide Dialog;
import 'package:flutter/material.dart' as material show Dialog;
import 'package:http/http.dart' as http;

import '../../mobile/update_logic.dart';
import '../../models/platform_model.dart';
import 'update_progress.dart';
import '../glass/portal_ui.dart';
import '../../mobile/glass/glass.dart';

const String _kReleaseApi =
    'https://api.github.com/repos/DENAYZE34/PortalDesk/releases/latest';


/// Shows the modal once for [updateUrl]'s version, fetching "what's new"
/// notes from the same GitHub release the Rust side already found. Safe to
/// call multiple times; the dialog itself is what the caller debounces via
/// the existing 'portal-update-closed' local option.
Future<void> showPortalUpdateDialog(
    BuildContext context, String updateUrl) async {
  final version = updateUrl.split('/').last;
  var notes = <String>[];
  try {
    final resp = await http
        .get(Uri.parse(_kReleaseApi),
            headers: {'Accept': 'application/vnd.github+json'})
        .timeout(const Duration(seconds: 8));
    if (resp.statusCode == 200) {
      final body = (jsonDecode(resp.body) as Map<String, dynamic>)['body'];
      notes = parseReleaseNotes(body is String ? body : null, max: 8);
    }
  } catch (_) {
    // Best-effort: the dialog still offers the update without a changelog.
  }
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.45),
    builder: (ctx) => _PortalUpdateDialog(
        version: version, updateUrl: updateUrl, notes: notes),
  );
}

class _PortalUpdateDialog extends StatelessWidget {
  final String version;
  final String updateUrl;
  final List<String> notes;
  const _PortalUpdateDialog(
      {required this.version, required this.updateUrl, required this.notes});

  @override
  Widget build(BuildContext context) {
    return material.Dialog(
      backgroundColor: Glass.surface,
      elevation: 0,
      insetPadding: const EdgeInsets.all(P.s24),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(P.rCard),
          side: BorderSide(color: Glass.edge())),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(P.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Доступно обновление', style: P.subhead),
              const SizedBox(height: P.s4),
              PortalStatus(text: 'PortalDesk $version'),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: P.s20),
                const Text('Что нового', style: P.bodyStrong),
                const SizedBox(height: P.s8),
                for (final n in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: P.s8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: P.s8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                                shape: BoxShape.circle, color: Glass.muted),
                            child: SizedBox(width: 4, height: 4),
                          ),
                        ),
                        const SizedBox(width: P.s12),
                        Expanded(
                            child: Text(n,
                                style: P.body.copyWith(color: Glass.soft))),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: P.s24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  PortalButton(
                    label: 'Позже',
                    large: true,
                    onPressed: () {
                      bind.mainSetLocalOption(
                          key: 'portal-update-closed', value: version);
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(width: P.s8),
                  PortalButton(
                    label: 'Обновить',
                    primary: true,
                    large: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      handleUpdate(updateUrl);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
