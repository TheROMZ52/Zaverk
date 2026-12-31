import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dictionary.dart';
import 'translator.dart';

const _bg = Color(0xFF090A0D);
const _panelColor = Color(0xFF111216);
const _panelDeep = Color(0xFF0C0D10);
const _ink = Color(0xFFF4EFE6);
const _soft = Color(0xFFB8B1A6);
const _muted = Color(0xFF7D7A76);
const _line = Color(0xFF292A2F);
const _blue = Color(0xFF7BDCFF);
const _coral = Color(0xFFFF866F);
const _lime = Color(0xFFD8F56D);

TextStyle _faStyle({double size = 14, FontWeight weight = FontWeight.w400, Color color = _ink, double height = 1.65}) => TextStyle(
  fontFamily: 'Vazirmatn',
  fontFamilyFallback: const ['NotoSansArabic', 'NotoSans', 'Roboto', 'sans-serif'],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

TextStyle _latinStyle({double size = 14, FontWeight weight = FontWeight.w600, Color color = _ink, double height = 1.35}) => TextStyle(
  fontFamily: 'SpaceGrotesk',
  fontFamilyFallback: const ['NotoSans', 'Roboto', 'sans-serif'],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: _bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ZaverkApp());
}

class ZaverkApp extends StatelessWidget {
  const ZaverkApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Žavërk',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      colorScheme: const ColorScheme.dark(primary: _blue, secondary: _coral, surface: _panelColor),
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
    ),
    home: const TranslatorPage(),
  );
}

class TranslatorPage extends StatefulWidget {
  const TranslatorPage({super.key});
  @override
  State<TranslatorPage> createState() => _TranslatorPageState();
}

class _TranslatorPageState extends State<TranslatorPage> {
  Lang from = Lang.fa;
  Lang to = Lang.zv;
  final inputCtrl = TextEditingController();
  String output = '';
  String status = 'آماده‌ام؛ متن را بنویس.';
  Timer? _translationTimer;
  int _translationRequest = 0;

  @override
  void initState() {
    super.initState();
    inputCtrl.addListener(_translateNow);
  }

  void _translateNow() {
    if (!mounted) return;
    _translationTimer?.cancel();
    final requestId = ++_translationRequest;
    final source = inputCtrl.text;
    final localResult = translate(source, from, to);
    final useOnline = (from == Lang.fa && to == Lang.en) || (from == Lang.en && to == Lang.fa);
    setState(() {
      output = localResult;
      status = source.trim().isEmpty
          ? 'آماده‌ام؛ متن را بنویس.'
          : useOnline
              ? 'در حال ترجمه واقعی؛ fallback داخلی آماده است.'
              : 'ترجمه آماده است؛ ${output.length} نویسه خروجی.';
    });
    if (source.trim().isEmpty || !useOnline) return;
    _translationTimer = Timer(const Duration(milliseconds: 350), () {
      _translateOnline(source, from, to, requestId);
    });
  }

  Future<void> _translateOnline(String source, Lang sourceLang, Lang targetLang, int requestId) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final chunks = _splitTranslationText(source);
      final translated = <String>[];
      for (final chunk in chunks) {
        if (requestId != _translationRequest) return;
        final uri = Uri.https('api.mymemory.translated.net', '/get', {
          'q': chunk,
          'langpair': '${sourceLang.name}|${targetLang.name}',
          'mt': '1',
        });
        final request = await client.getUrl(uri).timeout(const Duration(seconds: 8));
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 12));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw HttpException('Translation service returned HTTP ${response.statusCode}');
        }
        final body = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 12));
        final data = jsonDecode(body) as Map<String, dynamic>;
        final responseData = data['responseData'] as Map<String, dynamic>?;
        final value = responseData?['translatedText']?.toString();
        if (value == null || value.isEmpty) throw const FormatException('No translation returned');
        translated.add(_decodeHtmlEntities(value));
      }
      if (!mounted || requestId != _translationRequest) return;
      final result = translated.join(' ').trim();
      setState(() {
        output = result;
        status = 'ترجمه واقعی آماده شد؛ ${result.length} نویسه خروجی.';
      });
    } catch (_) {
      if (!mounted || requestId != _translationRequest) return;
      setState(() {
        output = translate(source, sourceLang, targetLang);
        status = 'سرویس آنلاین در دسترس نبود؛ fallback داخلی نمایش داده شد.';
      });
    } finally {
      client.close(force: true);
    }
  }

  List<String> _splitTranslationText(String source) {
    final chunks = <String>[];
    final words = source.split(RegExp(r'\s+'));
    var current = '';
    for (final word in words) {
      if (word.isEmpty) continue;
      final candidate = current.isEmpty ? word : '$current $word';
      if (utf8.encode(candidate).length <= 450) {
        current = candidate;
      } else {
        if (current.isNotEmpty) chunks.add(current);
        current = word;
        if (utf8.encode(current).length > 450) {
          final part = StringBuffer();
          for (final rune in current.runes) {
            final character = String.fromCharCode(rune);
            if (utf8.encode('$part$character').length > 450 && part.isNotEmpty) {
              chunks.add(part.toString());
              part.clear();
            }
            part.write(character);
          }
          current = part.toString();
        }
      }
    }
    if (current.isNotEmpty) chunks.add(current);
    return chunks;
  }

  String _decodeHtmlEntities(String value) {
    var text = value
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'");
    return text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      return String.fromCharCode(int.tryParse(match.group(1)!) ?? 0xFFFD);
    });
  }

  void _changeLanguage(Lang? value, {required bool source}) {
    if (value == null) return;
    setState(() {
      if (source) {
        if (value == to) to = from;
        from = value;
      } else {
        if (value == from) from = to;
        to = value;
      }
      output = translate(inputCtrl.text, from, to);
    });
    _translateNow();
  }

  void _swap() {
    final previousOutput = output;
    setState(() {
      final previous = from;
      from = to;
      to = previous;
    });
    inputCtrl.value = TextEditingValue(
      text: previousOutput,
      selection: TextSelection.collapsed(offset: previousOutput.length),
    );
  }

  void _clear() {
    inputCtrl.clear();
    setState(() { output = ''; status = 'متن پاک شد.'; });
  }

  void _insertChar(String character) {
    final selection = inputCtrl.selection;
    final start = selection.isValid ? selection.start : inputCtrl.text.length;
    final end = selection.isValid ? selection.end : inputCtrl.text.length;
    final next = inputCtrl.text.replaceRange(start, end, character);
    inputCtrl.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + character.length),
    );
  }

  Future<void> _copy(String value) async {
    if (value.isEmpty) {
      _toast('چیزی برای کپی‌کردن نیست.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: value));
    _toast('کپی شد.');
  }

  Future<void> _paste() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null) inputCtrl.text = data!.text!;
    } catch (_) {
      _toast('دسترسی به کلیپ‌بورد ممکن نیست.');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message, style: _faStyle(size: 12)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF202329),
        duration: const Duration(seconds: 2),
      ));
  }

  void _showPrivacy() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panelColor,
        title: Text('حریم خصوصی ژاورک', style: _faStyle(size: 17, weight: FontWeight.w800)),
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Text(
              'ژاورک برای استفاده به حساب کاربری نیاز ندارد و در نسخه فعلی، تاریخچه ترجمه یا پروفایل کاربر ایجاد نمی‌کند.\n\n'
              'ترجمه فارسی ↔ انگلیسی برای پردازش از طریق HTTPS به سرویس MyMemory ارسال می‌شود؛ بنابراین متن این دو حالت در اختیار آن سرویس ثالث قرار می‌گیرد و تابع سیاست‌های حریم خصوصی همان سرویس است. متن‌های محرمانه، رمزها و اطلاعات حساس را وارد نکنید.\n\n'
              'ترجمه فارسی ↔ ژاورک و انگلیسی ↔ ژاورک روی دستگاه انجام می‌شود. برنامه فقط هنگام انتخاب دکمه‌های کپی یا چسباندن با کلیپ‌بورد تعامل می‌کند.\n\n'
              'نسخه کامل سیاست حریم خصوصی در وب‌سایت پروژه در دسترس است.',
              style: _faStyle(size: 12, color: _soft, height: 1.9),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('متوجه شدم', style: _faStyle(size: 12, color: _blue)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    inputCtrl.removeListener(_translateNow);
    inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth > 640;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 18, wide ? 28 : 16, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 18),
                  _hero(wide),
                  const SizedBox(height: 14),
                  _alphabetPanel(),
                  const SizedBox(height: 14),
                  _translatorPanel(),
                  const SizedBox(height: 14),
                  _referencePanels(wide),
                  const SizedBox(height: 18),
                  Column(
                    children: [
                      Center(child: Text('ŽAVËRK  •  LANGUAGE LAB', style: _latinStyle(size: 9, color: _muted, weight: FontWeight.w500))),
                      TextButton.icon(
                        onPressed: _showPrivacy,
                        icon: const Icon(Icons.privacy_tip_outlined, size: 15),
                        label: Text('حریم خصوصی', style: _faStyle(size: 10, color: _soft)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    ),
  );

  Widget _header() => Row(
    children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF101820),
          border: Border.all(color: _blue.withOpacity(.4)),
          boxShadow: [BoxShadow(color: _blue.withOpacity(.08), blurRadius: 24)],
        ),
        child: ClipOval(
          child: Image.asset('assets/logo.png', fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(child: Text('Ž', style: _latinStyle(size: 24, color: _blue, weight: FontWeight.w800)))),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('LANGUAGE LAB', style: _latinStyle(size: 9, color: _blue, weight: FontWeight.w700)),
        Text('مترجم ژاورک', style: _faStyle(size: 19, weight: FontWeight.w800)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(.025), border: Border.all(color: const Color(0xFF3A3531)), borderRadius: BorderRadius.circular(9)),
        child: Text('Žavërk • v10.0', style: _latinStyle(size: 9, color: _soft)),
      ),
    ],
  );

  Widget _hero(bool wide) => Container(
    padding: EdgeInsets.all(wide ? 26 : 20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _line),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_panelColor, _panelDeep]),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.22), blurRadius: 28, offset: const Offset(0, 14))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('FA  ↔  EN  ↔  ŽAVËRK', style: _latinStyle(size: 10, color: _blue, weight: FontWeight.w700)),
      const SizedBox(height: 12),
      Text('سه زبان،', style: _faStyle(size: wide ? 35 : 31, weight: FontWeight.w800, height: 1.25)),
      ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(colors: [_ink, _blue, _coral]).createShader(bounds),
        child: Text('یک ابزار شخصی.', style: _faStyle(size: wide ? 35 : 31, weight: FontWeight.w800, color: Colors.white, height: 1.3)),
      ),
      const SizedBox(height: 10),
      Text('یک مترجم کوچک و سریع برای تبدیل متن بین فارسی، انگلیسی و ژاورک؛ با واژه‌نامه داخلی و fallback کاراکتری برای کلمه‌های ناشناخته.', style: _faStyle(size: 12, color: _soft, height: 1.9)),
      const SizedBox(height: 16),
      Wrap(spacing: 7, runSpacing: 7, children: [
        _chip('ترجمه در لحظه', _blue), _chip('۳ زبان', _lime), _chip('fallback کاراکتری', _coral), _chip('کپی و چسباندن', _soft),
      ]),
      const SizedBox(height: 18),
      Container(height: 1, color: _line),
      const SizedBox(height: 14),
      Row(children: [
        Container(width: 7, height: 7, decoration: const BoxDecoration(color: _lime, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('نمونه‌های ژاورک', style: _faStyle(size: 12, weight: FontWeight.w700, color: _soft)),
      ]),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _heroSpecimen('فارسی', 'بازی', 'VæƵ'),
        _heroSpecimen('فارسی', 'سلام', 'Šævra'),
        _heroSpecimen('English', 'I love you.', 'Në Vü Drøklæv'),
      ]),
    ]),
  );

  Widget _chip(String label, Color accent) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: _panelDeep, border: Border.all(color: accent.withOpacity(.22)), borderRadius: BorderRadius.circular(9)),
    child: Text(label, style: _faStyle(size: 10, color: _soft, weight: FontWeight.w500)),
  );

  Widget _heroSpecimen(String type, String source, String target) => Container(
    constraints: const BoxConstraints(minWidth: 132),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: Colors.black.withOpacity(.18), border: Border.all(color: _line), borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(type.toUpperCase(), style: _latinStyle(size: 8, color: _muted)),
      const SizedBox(height: 5),
      Text(source, style: _faStyle(size: 12, weight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(target, textDirection: TextDirection.ltr, style: _latinStyle(size: 14, color: _blue, weight: FontWeight.w700)),
    ]),
  );

  Widget _alphabetPanel() => _panel(
    title: 'الفبای ژاورک',
    subtitle: 'ŽAVËRK ALPHABET',
    child: Wrap(spacing: 6, runSpacing: 7, children: [
      for (final char in specialChars) InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _insertChar(char),
        child: Container(
          width: 39, height: 39,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: _panelDeep, border: Border.all(color: _line), borderRadius: BorderRadius.circular(8)),
          child: Text(char, style: _latinStyle(size: 15, color: const Color(0xFFDBF6FF))),
        ),
      ),
    ]),
  );

  Widget _translatorPanel() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _panelColor, border: Border.all(color: _line), borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.2), blurRadius: 24, offset: const Offset(0, 12))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: _languagePicker(from, source: true)),
        IconButton(onPressed: _swap, tooltip: 'جابه‌جایی زبان‌ها', icon: const Icon(Icons.swap_horiz_rounded), color: _blue, iconSize: 25),
        Expanded(child: _languagePicker(to, source: false)),
      ]),
      const SizedBox(height: 12),
      _textPane(isInput: true),
      const SizedBox(height: 10),
      _textPane(isInput: false),
      if ((from == Lang.fa && to == Lang.en) || (from == Lang.en && to == Lang.fa)) ...[
        const SizedBox(height: 8),
        Text('برای ترجمه دقیق فارسی و انگلیسی، متن به سرویس MyMemory فرستاده می‌شود؛ اگر سرویس در دسترس نباشد، fallback داخلی فعال می‌ماند.', style: _faStyle(size: 9, color: _muted)),
      ],
      const SizedBox(height: 10),
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: BoxDecoration(color: const Color(0xFF0C1115), border: Border.all(color: const Color(0xFF202A31)), borderRadius: BorderRadius.circular(10)), child: Text(status, style: _faStyle(size: 10, color: const Color(0xFF9FB6C0)))),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _actionButton(Icons.delete_outline_rounded, 'پاک کردن', _clear),
        _actionButton(Icons.content_copy_rounded, 'کپی ورودی', () => _copy(inputCtrl.text)),
        _actionButton(Icons.paste_rounded, 'چسباندن', _paste),
        _actionButton(Icons.copy_all_rounded, 'کپی نتیجه', () => _copy(output)),
      ]),
    ]),
  );

  Widget _languagePicker(Lang value, {required bool source}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: _panelDeep, border: Border.all(color: const Color(0xFF30343A)), borderRadius: BorderRadius.circular(11)),
    child: DropdownButtonHideUnderline(child: DropdownButton<Lang>(
      value: value,
      isExpanded: true,
      dropdownColor: const Color(0xFF1A1B20),
      iconEnabledColor: _blue,
      style: _faStyle(size: 12, weight: FontWeight.w600),
      items: Lang.values.map((lang) => DropdownMenuItem(value: lang, child: Text(langLabel(lang), style: lang == Lang.en || lang == Lang.zv ? _latinStyle(size: 12) : _faStyle(size: 12)))).toList(),
      onChanged: (next) => _changeLanguage(next, source: source),
    )),
  );

  Widget _textPane({required bool isInput}) {
    final lang = isInput ? from : to;
    final text = isInput ? inputCtrl.text : output;
    return Container(
      decoration: BoxDecoration(color: _panelDeep, border: Border.all(color: const Color(0xFF23272D)), borderRadius: BorderRadius.circular(15)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 8),
          child: Row(children: [
            Expanded(child: Text(isInput ? 'متن شما' : 'نتیجه ترجمه', style: _faStyle(size: 11, weight: FontWeight.w700, color: _soft))),
            Text('${isInput ? 'INPUT' : 'OUTPUT'} · ${langCode(lang)}', style: _latinStyle(size: 8, color: _muted)),
            if (!isInput && output.isNotEmpty) IconButton(visualDensity: VisualDensity.compact, onPressed: () => _copy(output), icon: const Icon(Icons.copy_rounded, size: 16), color: _blue, tooltip: 'کپی نتیجه'),
          ]),
        ),
        if (isInput)
          TextField(
            controller: inputCtrl,
            minLines: 4,
            maxLines: 7,
            textDirection: isRtl(lang) ? TextDirection.rtl : TextDirection.ltr,
            textAlign: isRtl(lang) ? TextAlign.right : TextAlign.left,
            textCapitalization: TextCapitalization.sentences,
            autocorrect: false,
            style: lang == Lang.zv || lang == Lang.en ? _latinStyle(size: 16, weight: FontWeight.w500, height: 1.65) : _faStyle(size: 16, height: 1.8),
            decoration: InputDecoration(
              hintText: switch (lang) { Lang.fa => 'مثلاً: ممد بریم بازی؟', Lang.en => 'e.g. I love you.', Lang.zv => 'مثلاً: Në Vü Drøklæv' },
              hintStyle: _faStyle(size: 12, color: const Color(0xFF55545A)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            ),
          )
        else
          Directionality(
            textDirection: isRtl(lang) ? TextDirection.rtl : TextDirection.ltr,
            child: Container(
              constraints: const BoxConstraints(minHeight: 116, maxHeight: 210),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 5, 14, 14),
              child: SingleChildScrollView(child: SelectableText(
                output.isEmpty ? 'نتیجه اینجا ظاهر می‌شود...' : output,
                textAlign: isRtl(lang) ? TextAlign.right : TextAlign.left,
                style: output.isEmpty ? _faStyle(size: 12, color: const Color(0xFF55545A)) : (lang == Lang.fa ? _faStyle(size: 16, height: 1.8) : _latinStyle(size: 17, color: const Color(0xFFC9F3FF), height: 1.65)),
              )),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 0, 13, 10),
          child: Align(alignment: Alignment.centerLeft, child: Text('${(isInput ? inputCtrl.text.length : output.length).toString().replaceAllMapped(RegExp(r'\d'), (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m.group(0)!)] )} نویسه', style: _faStyle(size: 9, color: _muted))),
        ),
      ]),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback action) => OutlinedButton.icon(
    onPressed: action,
    icon: Icon(icon, size: 16),
    label: Text(label, style: _faStyle(size: 10, weight: FontWeight.w600)),
    style: OutlinedButton.styleFrom(foregroundColor: _soft, side: const BorderSide(color: _line), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
  );

  Widget _referencePanels(bool wide) {
    final words = sampleWords.map((e) => _wordTile(e[0], e[1])).toList();
    final phrases = samplePhrases.map((e) => _phraseTile(e[0], e[1])).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _panel(title: 'واژه‌های پایه ژاورک', subtitle: 'BASIC VOCABULARY', child: GridView.count(
        crossAxisCount: wide ? 4 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: wide ? 1.7 : 1.35,
        children: words,
      )),
      const SizedBox(height: 12),
      _panel(title: 'جمله‌های نمونه ژاورک', subtitle: 'SPECIMENS', child: Column(children: [
        for (final phrase in phrases) Padding(padding: const EdgeInsets.only(bottom: 8), child: phrase),
      ])),
    ]);
  }

  Widget _wordTile(String fa, String zv) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: _panelDeep, border: Border.all(color: const Color(0xFF25282D)), borderRadius: BorderRadius.circular(11)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(zv, textDirection: TextDirection.ltr, style: _latinStyle(size: 13, color: _blue, weight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(fa, style: _faStyle(size: 10, color: _muted)),
    ]),
  );

  Widget _phraseTile(String fa, String zv) => Material(
    color: _panelDeep,
    borderRadius: BorderRadius.circular(11),
    child: InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () {
        setState(() { from = Lang.fa; to = Lang.zv; });
        inputCtrl.text = fa;
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFF25282D)), borderRadius: BorderRadius.circular(11)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fa, style: _faStyle(size: 12, weight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(zv, textDirection: TextDirection.ltr, style: _latinStyle(size: 12, color: _blue)),
          const SizedBox(height: 4),
          Text('برای انتقال به مترجم لمس کن', style: _faStyle(size: 9, color: _muted)),
        ]),
      ),
    ),
  );

  Widget _panel({required String title, required String subtitle, required Widget child}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _panelColor, border: Border.all(color: _line), borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text(title, style: _faStyle(size: 12, weight: FontWeight.w700))), Text(subtitle, style: _latinStyle(size: 8, color: _muted))]),
      const SizedBox(height: 12),
      child,
    ]),
  );
}
