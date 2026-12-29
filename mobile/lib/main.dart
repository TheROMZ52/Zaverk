import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dictionary.dart';
import 'translator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const ZaverkApp());
}

class ZaverkApp extends StatelessWidget {
  const ZaverkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Žavërk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090A0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7BDCFF),
          secondary: Color(0xFFFF866F),
          surface: Color(0xFF111216),
        ),
        useMaterial3: true,
      ),
      home: const TranslatorPage(),
    );
  }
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

  @override
  void initState() {
    super.initState();
    inputCtrl.addListener(() {
      setState(() => output = translate(inputCtrl.text, from, to));
    });
  }

  void _swap() {
    setState(() {
      final tmp = from;
      from = to;
      to = tmp;
      inputCtrl.text = output;
      output = translate(inputCtrl.text, from, to);
    });
  }

  void _clear() {
    inputCtrl.clear();
    setState(() => output = '');
  }

  void _insertChar(String ch) {
    final sel = inputCtrl.selection;
    final text = inputCtrl.text;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final newText = text.replaceRange(start, end, ch);
    inputCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
  }

  @override
  void dispose() {
    inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF7BDCFF).withOpacity(0.4)),
                      image: const DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Žavërk', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                      Text('Offline Translator', style: TextStyle(fontSize: 12, color: Color(0xFF7D7A76))),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(child: _langDropdown(from, true)),
                  IconButton(onPressed: _swap, icon: const Icon(Icons.swap_horiz_rounded), color: const Color(0xFF7BDCFF)),
                  Expanded(child: _langDropdown(to, false)),
                ],
              ),
            ),
            Expanded(child: _box('INPUT · ${langLabel(from).toUpperCase()}', isInput: true)),
            Expanded(child: _box('OUTPUT · ${langLabel(to).toUpperCase()}', isInput: false)),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final ch in specialChars)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(ch, style: const TextStyle(fontSize: 16)),
                        onPressed: () => _insertChar(ch),
                        backgroundColor: const Color(0xFF1A1B20),
                        side: const BorderSide(color: Color(0xFF292A2F)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: OutlinedButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: const Text('پاک کردن'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7D7A76),
                  side: const BorderSide(color: Color(0xFF292A2F)),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(String label, {required bool isInput}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111216),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF292A2F)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF7D7A76), letterSpacing: 0.5)),
                  if (!isInput && output.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: output));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('کپی شد'), duration: Duration(seconds: 1)),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      color: const Color(0xFF7BDCFF),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
            Expanded(
              child: isInput
                  ? TextField(
                      controller: inputCtrl,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(fontSize: 18, height: 1.4),
                      decoration: const InputDecoration(
                        hintText: 'متن را بنویس...',
                        hintStyle: TextStyle(color: Color(0xFF3A3531)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        output.isEmpty ? '...' : output,
                        style: TextStyle(
                          fontSize: 18, height: 1.4,
                          color: output.isEmpty ? const Color(0xFF3A3531) : const Color(0xFFF4EFE6),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _langDropdown(Lang current, bool isFrom) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111216),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF292A2F)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Lang>(
          value: current,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1B20),
          items: Lang.values.map((l) => DropdownMenuItem(value: l, child: Text(langLabel(l)))).toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              if (isFrom) from = v; else to = v;
              output = translate(inputCtrl.text, from, to);
            });
          },
        ),
      ),
    );
  }
}
