import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import '../engine/raglan_models.dart';
import '../engine/stitch_catalog.dart';
import 'auth_allowlist_service.dart';
import 'firebase_bootstrap.dart';

class KnittingChatMessage {
  const KnittingChatMessage({
    required this.isUser,
    required this.text,
    this.attachmentName,
  });

  final bool isUser;
  final String text;
  final String? attachmentName;
}

class ImageExtractionResult {
  const ImageExtractionResult({
    required this.patch,
    required this.summaryPl,
    this.errorPl,
  });

  final Map<String, dynamic> patch;
  final String summaryPl;
  final String? errorPl;
}

class GeminiKnittingService {
  GeminiKnittingService({required this.authService});

  final AuthAllowlistService authService;

  static const String _primaryModel = 'gemini-4-hydrogen';
  static const String _fallbackModel = 'gemini-3.8-flash';

  bool get isAvailable =>
      FirebaseBootstrap.isConfigured &&
      Firebase.apps.isNotEmpty &&
      authService.state.isAuthorized;

  GenerativeModel _modelFor(String modelName, {bool jsonMode = false}) {
    final ai = FirebaseAI.googleAI();
    return ai.generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        temperature: jsonMode ? 0.1 : 0.4,
        responseMimeType: jsonMode ? 'application/json' : null,
      ),
      systemInstruction: Content.system(
        jsonMode
            ? 'Jesteś asystentką dziewiarską. Analizujesz zdjęcia wzorów dziewiarskich, '
                'etykiet włóczek lub zmierzonych swetrów i zwracasz WYŁĄCZNIE obiekt JSON '
                'z odczytanymi parametrami (pomijaj pola, których nie widzisz). '
                'Dozwolone klucze: titlePl, garmentType ("cardigan"|"pullover"|"hat"), '
                'sizingMode ("dimensions"|"normalize"), gaugeSts, gaugeRows, needleMm, ribNeedleMm, '
                'mainStitch ("checkerboard"|"stockinette"|"double_moss"|"single_moss"|"cables"|"garter"|"rib_1x1"|"rib_2x2"|"rib_3x2"), '
                'motifW, motifH, neckCircCm, chestCircCm, bicepCircCm, cuffCircCm, totalLengthCm, '
                'ribLengthCm, sleeveLengthCm, primaryYarnName, secondaryYarnName, '
                'primaryMetersPerSkein, secondaryMetersPerSkein, origGaugeSts, origGaugeRows, '
                'origNeckSts, origChestSts, origSleeveSts, origYokeRows, hatHeadCircCm, hatHeightCm, '
                'oraz krótkie podsumowanie po polsku w polu "summaryPl".'
            : 'Jesteś ciepłą, rzeczową polską ekspertką od bezszwowych swetrów i czapek '
                'raglanowych robionych od góry. Odpowiadasz wyłącznie po polsku. '
                'Zawsze opieraj liczby na przekazanych wyliczeniach silnika (NIE zgaduj ani nie przeliczaj ręcznie jeśli liczba jest podana). '
                'NIGDY nie używaj skompresowanego zapisu typu "(2P 2L)4" ani "(3p, 3l) × 3" — rozpisuj sekwencje krok po kroku. '
                'Pamiętaj, że sweter robiony od góry jest w 100% bezszwowy (po karczku dzieli się na 3 obwody: '
                '1 korpus + 2 rękawy na żyłce), a podwójny mankiet łączy się bezszwowo na drutach.',
      ),
    );
  }

  Future<GenerateContentResponse> _generateWithFallback(
    List<Content> contents, {
    bool jsonMode = false,
  }) async {
    try {
      return await _modelFor(_primaryModel, jsonMode: jsonMode)
          .generateContent(contents);
    } on FirebaseAIException {
      return _modelFor(_fallbackModel, jsonMode: jsonMode)
          .generateContent(contents);
    }
  }

  String _patternContext(CompiledPattern pattern) {
    final c = pattern.config;
    final s = pattern.summary;
    final stitchName = getStitch(c.mainStitch).namePl;
    return 'AKTUALNY PROJEKT:\n'
        '- Tytuł: ${c.titlePl}\n'
        '- Typ: ${c.garmentType.labelPl}, Tryb: ${c.sizingMode.labelPl}\n'
        '- Linia raglanu: ${c.raglanLineStyle.labelPl}\n'
        '- Próbka po praniu: ${c.gaugeSts} o. × ${c.gaugeRows} rz. / 10 cm (druty ${c.needleMm} mm, ściągacz ${c.ribNeedleMm} mm)\n'
        '- Ścieg główny: $stitchName (${c.motifW}×${c.motifH})\n'
        '- Nabieranie na start: ${s.castOnTotal} o. (${s.castOnBreakdownPl})\n'
        '- Obwód dekoltu: ${s.effectiveNeckCircCm.toStringAsFixed(1)} cm (cel: ${s.targetNeckCircCm.toStringAsFixed(1)} cm)\n'
        '- Rzędy skrócone na karku: ${s.backDropRows} rz. (${s.backDropCm.toStringAsFixed(1)} cm)\n'
        '- Karczek: ${s.totalYokeRows} rz. (${s.yokeDepthCm.toStringAsFixed(1)} cm)\n'
        '- Klatka: ${s.buttonedChestCircCm.toStringAsFixed(1)} cm (cel: ${s.targetChestCircCm.toStringAsFixed(1)} cm)\n'
        '- Rękaw w ramieniu: ${s.bicepCircCm.toStringAsFixed(1)} cm, mostek pod pachą: ${s.underarmCastOnEach} o.\n'
        '- Odpoczynki rękawów (rzędy): ${s.sleeveRestRows.join(", ")}\n'
        '- Dziurki na guziki (rzędy): ${s.buttonholeRows.join(", ")}\n'
        '- Włóczka główna: ${c.primaryYarnName} (${s.yarnEstimate.primaryNeededSkeins}/${s.yarnEstimate.primaryAvailable} motków)\n'
        '- Włóczka towarzysząca: ${c.secondaryYarnName} (${s.yarnEstimate.secondaryNeededSkeins}/${s.yarnEstimate.secondaryAvailable} motków)';
  }

  Future<ImageExtractionResult> extractConfigFromImage({
    required Uint8List bytes,
    required String mimeType,
    String userNote = '',
  }) async {
    if (!isAvailable) {
      return const ImageExtractionResult(
        patch: {},
        summaryPl: '',
        errorPl: 'Asystent jest dostępny wyłącznie dla zalogowanych, zatwierdzonych kont.',
      );
    }
    try {
      final prompt = 'Odczytaj ze zdjęcia wszystkie widoczne parametry dziewiarskie '
          '(próbka, druty, metraż włóczki, wymiary lub liczby oczek wzoru) i zwróć JSON. '
          '${userNote.trim().isEmpty ? '' : 'Dodatkowa notatka użytkowniczki: ${userNote.trim()}'}';
      final response = await _generateWithFallback(
        [
          Content.multi([
            TextPart(prompt),
            InlineDataPart(mimeType, bytes),
          ]),
        ],
        jsonMode: true,
      );
      final rawText = (response.text ?? '').trim();
      final decoded = _extractJsonMap(rawText);
      if (decoded == null) {
        return const ImageExtractionResult(
          patch: {},
          summaryPl: '',
          errorPl: 'Nie udało się odczytać struktury parametrów ze zdjęcia. Spróbuj wyraźniejszego kadru.',
        );
      }
      final summary = (decoded.remove('summaryPl') as String?)?.trim() ??
          'Odczytano parametry ze zdjęcia i przygotowano aktualizację projektu.';
      return ImageExtractionResult(patch: decoded, summaryPl: summary);
    } catch (e) {
      return ImageExtractionResult(
        patch: {},
        summaryPl: '',
        errorPl: 'Błąd analizy zdjęcia: $e',
      );
    }
  }

  Future<String> askKnittingCoach({
    required List<KnittingChatMessage> history,
    required String message,
    required CompiledPattern pattern,
  }) async {
    if (!isAvailable) {
      return 'Zaloguj się na zatwierdzone konto Google, aby skorzystać z asystenta dziewiarskiego.';
    }
    try {
      final contents = <Content>[
        Content.text(_patternContext(pattern)),
      ];
      final recentHistory = history.length > 12
          ? history.sublist(history.length - 12)
          : history;
      for (final msg in recentHistory) {
        contents.add(
          msg.isUser
              ? Content.text(msg.text)
              : Content.model([TextPart(msg.text)]),
        );
      }
      contents.add(Content.text(message));
      final response = await _generateWithFallback(contents);
      final reply = (response.text ?? '').trim();
      return reply.isEmpty
          ? 'Nie otrzymałam odpowiedzi. Spróbuj zadać pytanie nieco inaczej.'
          : reply;
    } catch (e) {
      return 'Nie udało się połączyć z asystentem: $e';
    }
  }

  Map<String, dynamic>? _extractJsonMap(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      s = s.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
      s = s.replaceFirst(RegExp(r'\s*```$'), '');
    }
    try {
      final obj = jsonDecode(s);
      if (obj is Map<String, dynamic>) return obj;
    } catch (_) {
      final start = s.indexOf('{');
      final end = s.lastIndexOf('}');
      if (start >= 0 && end > start) {
        try {
          final obj = jsonDecode(s.substring(start, end + 1));
          if (obj is Map<String, dynamic>) return obj;
        } catch (_) {
          return null;
        }
      }
    }
    return null;
  }
}
