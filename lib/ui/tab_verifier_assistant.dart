import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/raglan_engine.dart';
import '../engine/raglan_models.dart';
import '../services/auth_allowlist_service.dart';
import '../services/gemini_knitting_service.dart';
import 'access_denied_panel.dart';
import 'studio_theme.dart';

class TabVerifierAssistantView extends StatefulWidget {
  const TabVerifierAssistantView({
    super.key,
    required this.activeProjectId,
    required this.pattern,
    required this.verifyRowNumber,
    required this.onVerifyRowChanged,
    required this.authService,
    required this.geminiService,
    required this.onApplyAiPatch,
    required this.onOpenAdminAllowlist,
    required this.onSignOut,
    this.photoPickerOverride,
  });

  final String activeProjectId;
  final CompiledPattern pattern;
  final int verifyRowNumber;
  final ValueChanged<int> onVerifyRowChanged;
  final AuthAllowlistService authService;
  final GeminiKnittingService geminiService;
  final Future<String?> Function(Map<String, dynamic> patch, String summaryPl)
      onApplyAiPatch;
  final VoidCallback onOpenAdminAllowlist;
  final VoidCallback onSignOut;
  final Future<({Uint8List bytes, String name, String mimeType})?> Function()?
      photoPickerOverride;

  @override
  State<TabVerifierAssistantView> createState() =>
      _TabVerifierAssistantViewState();
}

class _TabVerifierAssistantViewState extends State<TabVerifierAssistantView> {
  final Map<String, int> _actualSections = {};
  final _rowCtrl = TextEditingController();
  final _chatCtrl = TextEditingController();
  final List<KnittingChatMessage> _chatHistory = [];

  bool _analyzingImage = false;
  bool _sendingChat = false;
  String? _aiNotice;
  Uint8List? _pendingImageBytes;
  String? _pendingImageName;

  @override
  void initState() {
    super.initState();
    _syncRowCtrl();
  }

  @override
  void didUpdateWidget(covariant TabVerifierAssistantView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.verifyRowNumber != widget.verifyRowNumber ||
        oldWidget.activeProjectId != widget.activeProjectId) {
      _syncRowCtrl();
      _actualSections.clear();
    }
  }

  void _syncRowCtrl() {
    _rowCtrl.text = widget.verifyRowNumber.toString();
  }

  @override
  void dispose() {
    _rowCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  void _runDemoRow27Extra() {
    final target = widget.pattern.rows.any((r) => r.rowNumber == 27)
        ? 27
        : widget.pattern.rows.first.rowNumber;
    widget.onVerifyRowChanged(target);
    final rowObj = widget.pattern.rows.firstWhere((r) => r.rowNumber == target);
    setState(() {
      _actualSections
        ..clear()
        ..addAll(rowObj.sectionCounts);
      final frontKey = _actualSections.containsKey('left_front')
          ? 'left_front'
          : _actualSections.keys.first;
      _actualSections[frontKey] = (_actualSections[frontKey] ?? 0) + 1;
    });
  }

  void _runDemoShiftedMarker() {
    final target = widget.pattern.rows.any((r) => r.rowNumber == 27)
        ? 27
        : widget.pattern.rows.first.rowNumber;
    widget.onVerifyRowChanged(target);
    final rowObj = widget.pattern.rows.firstWhere((r) => r.rowNumber == target);
    setState(() {
      _actualSections
        ..clear()
        ..addAll(rowObj.sectionCounts);
      final keys = _actualSections.keys.toList();
      if (keys.length >= 2) {
        final k1 = _actualSections.containsKey('left_sleeve')
            ? 'left_sleeve'
            : keys[0];
        final k2 = _actualSections.containsKey('raglan_3')
            ? 'raglan_3'
            : keys[1];
        _actualSections[k1] = (_actualSections[k1] ?? 0) + 1;
        _actualSections[k2] = (_actualSections[k2] ?? 0) - 1;
      }
    });
  }

  static const int _maxPhotoBytes = 10 * 1024 * 1024;
  static const Set<String> _allowedPhotoExts = {'jpg', 'jpeg', 'png', 'webp'};

  Future<void> _pickAndAnalyzePhoto() async {
    if (_analyzingImage) return;
    var startedAnalyzing = false;
    try {
      final Uint8List bytes;
      final String fileName;
      final String mime;
      final override = widget.photoPickerOverride;
      if (override != null) {
        final picked = await override();
        if (picked == null) return;
        bytes = picked.bytes;
        fileName = picked.name;
        mime = picked.mimeType;
      } else {
        final file = await FilePicker.pickFile(
          type: FileType.image,
          dialogTitle: 'Wybierz zdjęcie wzoru, etykiety włóczki lub swetra',
        );
        if (file == null) return;
        final ext = (file.extension ?? '').toLowerCase();
        if (!_allowedPhotoExts.contains(ext)) {
          if (!mounted) return;
          setState(() {
            _aiNotice =
                'Nieobsługiwany format pliku (wybierz JPG, PNG lub WEBP).';
          });
          return;
        }
        final knownSize = file.lengthSync();
        if (knownSize != null && knownSize > _maxPhotoBytes) {
          if (!mounted) return;
          setState(() {
            _aiNotice = 'Wybrane zdjęcie jest zbyt duże (maks. 10 MB).';
          });
          return;
        }
        bytes = await file.readAsBytes();
        if (bytes.length > _maxPhotoBytes) {
          if (!mounted) return;
          setState(() {
            _aiNotice = 'Wybrane zdjęcie jest zbyt duże (maks. 10 MB).';
          });
          return;
        }
        fileName = file.name;
        mime = ext == 'png'
            ? 'image/png'
            : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
      }
      if (!mounted) return;

      startedAnalyzing = true;
      setState(() {
        _pendingImageBytes = bytes;
        _pendingImageName = fileName;
        _analyzingImage = true;
        _aiNotice = 'Analizuję zdjęcie „$fileName”...';
      });

      final res = await widget.geminiService.extractConfigFromImage(
        bytes: bytes,
        mimeType: mime,
        userNote: _chatCtrl.text.trim(),
      );
      if (!mounted) return;
      if (res.errorPl != null) {
        setState(() {
          _aiNotice = res.errorPl;
        });
        return;
      }
      final outcome = await widget.onApplyAiPatch(res.patch, res.summaryPl);
      if (!mounted) return;
      if (outcome == null) {
        setState(() {
          _aiNotice = 'Anulowano zastosowanie odczytu ze zdjęcia.';
        });
        return;
      }
      setState(() {
        _aiNotice = outcome;
        _chatHistory.add(
          KnittingChatMessage(
            isUser: true,
            text: 'Przeanalizuj zdjęcie i przelicz wzór.',
            attachmentName: fileName,
          ),
        );
        _chatHistory.add(
          KnittingChatMessage(
            isUser: false,
            text:
                '${res.summaryPl}\n\nZaktualizowałam pola projektu — przeliczenie oczek i wizualizacja 3D zostały odświeżone automatycznie.',
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiNotice = 'Nie udało się wczytać zdjęcia: $e';
      });
    } finally {
      if (startedAnalyzing && mounted) {
        setState(() => _analyzingImage = false);
      }
    }
  }

  Future<void> _sendChat() async {
    final msg = _chatCtrl.text.trim();
    if (msg.isEmpty || _sendingChat) return;
    _chatCtrl.clear();
    final priorHistory = List<KnittingChatMessage>.from(_chatHistory);
    setState(() {
      _sendingChat = true;
      _aiNotice = null;
      _chatHistory.add(KnittingChatMessage(isUser: true, text: msg));
    });
    final reply = await widget.geminiService.askKnittingCoach(
      history: priorHistory,
      message: msg,
      pattern: widget.pattern,
    );
    if (!mounted) return;
    setState(() {
      _sendingChat = false;
      _chatHistory.add(KnittingChatMessage(isUser: false, text: reply));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 1060;
    final verifierCard = _buildVerifier(context);
    final assistantCard = _buildAssistant(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: verifierCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: assistantCard),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    verifierCard,
                    const SizedBox(height: 16),
                    assistantCard,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildVerifier(BuildContext context) {
    final theme = Theme.of(context);
    final maxRow = widget.pattern.rows.isNotEmpty
        ? widget.pattern.rows.last.rowNumber
        : 1;
    final safeRow = widget.verifyRowNumber.clamp(1, maxRow);
    final diag = RaglanEngine.diagnoseRow(
      widget.pattern,
      safeRow,
      actualSections: _actualSections.isEmpty ? null : _actualSections,
    );
    final metas = widget.pattern.sectionsMeta;
    final totalExp = diag.expectedTotal > 0 ? diag.expectedTotal : 1;

    final statusColor = diag.status == 'ok'
        ? StudioColors.sage
        : (diag.status == 'mismatch'
              ? StudioColors.crimson
              : StudioColors.teal);

    return SectionCard(
      title: 'Weryfikator Oczek i Detektyw Błędów',
      subtitle: 'Sprawdź dowolny rząd i napraw drobne błędy bez prucia',
      icon: Icons.fact_check_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _rowCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Rząd (1–$maxRow)'),
                  onSubmitted: (v) {
                    final n = int.tryParse(v.trim());
                    if (n != null) {
                      setState(() => _actualSections.clear());
                      widget.onVerifyRowChanged(n.clamp(1, maxRow));
                    }
                  },
                ),
              ),
              for (final q in const [6, 8, 9, 11, 27, 52])
                if (q <= maxRow)
                  ActionChip(
                    label: Text('Rz. $q'),
                    onPressed: () {
                      setState(() => _actualSections.clear());
                      widget.onVerifyRowChanged(q);
                    },
                  ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _runDemoRow27Extra,
                icon: const Icon(Icons.science_outlined, size: 16),
                label: const Text('Demo: Rząd 27 (+1 o. na lewym przodzie)'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _runDemoShiftedMarker,
                icon: const Icon(Icons.compare_arrows, size: 16),
                label: const Text('Demo: przesunięty marker'),
              ),
              if (_actualSections.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() => _actualSections.clear()),
                  child: const Text('Wyczyść wpisane'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Oczekiwane w rzędzie ${diag.rowNumber} (${diag.side}): ${diag.expectedTotal} o.'
                  '${diag.actualTotal != null ? ' · Wpisano: ${diag.actualTotal} o. (${(diag.diffTotal ?? 0) > 0 ? '+${diag.diffTotal}' : diag.diffTotal})' : ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Układ na drucie: ${diag.needleLayoutPl}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Proportional zone marker bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 22,
              child: Row(
                children: [
                  for (var i = 0; i < metas.length; i++)
                    Expanded(
                      flex: (diag.expectedSections[metas[i].id] ?? 1).clamp(
                        1,
                        totalExp,
                      ),
                      child: Tooltip(
                        message:
                            '${metas[i].labelPl}: ${diag.expectedSections[metas[i].id] ?? 0} o.',
                        child: Container(
                          color: StudioColors
                              .zonePalette[i % StudioColors.zonePalette.length],
                          alignment: Alignment.center,
                          child: Text(
                            '${diag.expectedSections[metas[i].id] ?? 0}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Policz oczka między markerami (kliknij − / + lub wpisz ręcznie):',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < metas.length; i++)
                _SectionCounterBox(
                  label: metas[i].labelPl,
                  expected: diag.expectedSections[metas[i].id] ?? 0,
                  actual: _actualSections[metas[i].id],
                  color: StudioColors
                      .zonePalette[i % StudioColors.zonePalette.length],
                  onChanged: (val) {
                    setState(() {
                      if (val == null) {
                        _actualSections.remove(metas[i].id);
                      } else {
                        _actualSections[metas[i].id] = val.clamp(0, 400);
                      }
                    });
                  },
                ),
            ],
          ),
          if (diag.hypotheses.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              'Diagnoza i naprawa bez prucia',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (final h in diag.hypotheses)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: StudioColors.amber.withValues(alpha: 0.38),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: StudioColors.amber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Pewność: ${h.confidence}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: StudioColors.amber,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            h.titlePl,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(h.evidencePl, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      'Jak naprawić: ${h.fixWithoutFroggingPl}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: StudioColors.sage,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildAssistant(BuildContext context) {
    final theme = Theme.of(context);
    final auth = widget.authService.state;

    return SectionCard(
      title: 'Asystent Dziewiarski',
      subtitle: 'Odczyt wzorów i etykiet ze zdjęć oraz pomoc krok po kroku',
      icon: Icons.auto_awesome_outlined,
      trailing: auth.isAdmin
          ? IconButton(
              tooltip: 'Zarządzaj listą kont',
              onPressed: widget.onOpenAdminAllowlist,
              icon: const Icon(Icons.admin_panel_settings_outlined),
            )
          : null,
      child: !auth.cloudConfigured
          ? Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tryb sieciowy asystenta nie jest jeszcze uruchomiony. Kalkulator, wizualizacja 3D, instrukcja krok po kroku i weryfikator oczek działają już w pełni bez logowania.',
                style: TextStyle(fontSize: 13, height: 1.45),
              ),
            )
          : !auth.isSignedIn
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Zaloguj się kontem Google, aby przesyłać zdjęcia wzorów lub etykiet włóczek i zadawać pytania dopasowane do Twojego bieżącego projektu.',
                  style: TextStyle(fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    await widget.authService.signInWithGoogle();
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Zaloguj przez Google'),
                ),
              ],
            )
          : (auth.isCheckingAccess || !auth.isAuthorized)
          ? UnauthorizedAccessPanel(
              authState: auth,
              onRecheckAccess: () => widget.authService.recheckAccess(),
              onSignOut: widget.onSignOut,
              compact: true,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _analyzingImage ? null : _pickAndAnalyzePhoto,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(
                    _analyzingImage
                        ? 'Analizuję zdjęcie...'
                        : 'Dodaj zdjęcie wzoru / etykiety / swetra',
                  ),
                ),
                if (_pendingImageBytes != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _pendingImageBytes!,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _pendingImageName ?? 'Wybrane zdjęcie',
                          style: theme.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_aiNotice != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _aiNotice!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: StudioColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  height: 290,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _chatHistory.isEmpty
                      ? Center(
                          child: Text(
                            'Zapytaj np.:\n„Czy starczy mi 5 motków moheru?”\n„Jak bezszwowo połączyć podwójny mankiet?”\n„Co poprawić, jeśli próbka wyszła 17×22?”',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _chatHistory.length,
                          itemBuilder: (ctx, i) {
                            final m = _chatHistory[i];
                            return Align(
                              alignment: m.isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                constraints: const BoxConstraints(maxWidth: 360),
                                decoration: BoxDecoration(
                                  color: m.isUser
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: m.isUser
                                      ? null
                                      : Border.all(
                                          color: theme.dividerColor.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                ),
                                child: Text(
                                  m.attachmentName != null
                                      ? '[${m.attachmentName}]\n${m.text}'
                                      : m.text,
                                  style: TextStyle(
                                    fontSize: 12.8,
                                    height: 1.4,
                                    color: m.isUser
                                        ? theme.colorScheme.onPrimary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Zadaj pytanie o bieżący wzór...',
                        ),
                        onSubmitted: (_) => _sendChat(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _sendingChat ? null : _sendChat,
                      child: _sendingChat
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send, size: 18),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _SectionCounterBox extends StatelessWidget {
  const _SectionCounterBox({
    required this.label,
    required this.expected,
    required this.actual,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int expected;
  final int? actual;
  final Color color;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final val = actual ?? expected;
    final diff = actual != null ? actual! - expected : 0;
    final borderCol = diff == 0
        ? color.withValues(alpha: 0.5)
        : StudioColors.crimson;

    return Container(
      width: 168,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderCol, width: diff != 0 ? 1.8 : 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Plan: $expected',
                style: const TextStyle(fontSize: 10.5),
              ),
              if (diff != 0)
                Text(
                  diff > 0 ? '+$diff' : '$diff',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: StudioColors.crimson,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 34,
                height: 34,
                child: IconButton.outlined(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  onPressed: () => onChanged(val - 1),
                  icon: const Icon(Icons.remove),
                ),
              ),
              Text(
                actual == null ? '—' : '$actual',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(
                width: 34,
                height: 34,
                child: IconButton.outlined(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  onPressed: () => onChanged(val + 1),
                  icon: const Icon(Icons.add),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
