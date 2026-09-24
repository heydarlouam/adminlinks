

import 'package:adminlinks/admin/global/multi_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';




class MultiLinkEditor extends StatefulWidget {
  final List<MultiLink> links;
  final ValueChanged<List<MultiLink>> onChanged;
  final Color primaryColor;
  final int maxLinks;

  const MultiLinkEditor({
    super.key,
    required this.links,
    required this.onChanged,
    this.primaryColor = Colors.blue,
    this.maxLinks = 10,
  });

  @override
  State<MultiLinkEditor> createState() => _MultiLinkEditorState();
}

class _MultiLinkEditorState extends State<MultiLinkEditor> {
  late List<_LinkRow> _rows;

  @override
  void initState() {
    super.initState();
    _rows = widget.links
        .map((l) => _LinkRow(name: l.name, url: l.url))
        .toList();
    if (_rows.isEmpty) _rows.add(_LinkRow());
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    if (_rows.length >= widget.maxLinks) return;
    setState(() => _rows.add(_LinkRow()));
  }

  void _removeRow(int index) {
    setState(() {
      _rows[index].dispose();
      _rows.removeAt(index);
      if (_rows.isEmpty) _rows.add(_LinkRow());
    });
    _notify();
  }

  void _notify() {
    final list = _rows
        .map((r) => MultiLink(
      name: r.nameCtrl.text.trim(),
      url: r.urlCtrl.text.trim(),
    ))
        .where((l) => l.url.isNotEmpty)
        .toList();
    widget.onChanged(list);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Typicons.link, color: widget.primaryColor, size: 20),
            const SizedBox(width: 8),
            const Text(
              'لینک‌ها',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_rows.where((r) => r.urlCtrl.text.trim().isNotEmpty).length} لینک',
                style: TextStyle(
                  fontSize: 11,
                  color: widget.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // لیست لینک‌ها
        ..._rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // شماره
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // نام
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: row.nameCtrl,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            hintText: 'نام (مثلاً خرید)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _notify(),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // حذف
                      IconButton(
                        icon: const Icon(
                          Typicons.trash,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _removeRow(i),
                        tooltip: 'حذف لینک',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // آدرس
                  TextField(
                    controller: row.urlCtrl,
                    textAlign: TextAlign.left,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: 'https://example.com',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(
                        Typicons.link,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ),
                    keyboardType: TextInputType.url,
                    onChanged: (_) {
                      setState(() {});
                      _notify();
                    },
                  ),
                ],
              ),
            ),
          );
        }),

        // دکمه افزودن
        if (_rows.length < widget.maxLinks)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addRow,
              icon: Icon(Typicons.plus_outline, size: 18, color: widget.primaryColor),
              label: Text(
                'افزودن لینک',
                style: TextStyle(color: widget.primaryColor),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: widget.primaryColor.withOpacity(0.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LinkRow {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController urlCtrl = TextEditingController();

  _LinkRow({String name = '', String url = ''}) {
    nameCtrl.text = name;
    urlCtrl.text = url;
  }

  void dispose() {
    nameCtrl.dispose();
    urlCtrl.dispose();
  }
}