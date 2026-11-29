import 'package:flutter/material.dart';

class MockSourceSnippet extends StatelessWidget {
  const MockSourceSnippet({super.key});

  static const Color _paper = Color(0xFFF6F5F1);
  static const Color _ink = Color(0xFF171717);
  static const Color _muted = Color(0xFF585858);
  static const Color _hairline = Color(0xFFC9C8C4);

  static const List<(String, String, String, String, String)> _rows =
      <(String, String, String, String, String)>[
        ('Cholesterol, Total', '228', '[H]', 'mg/dL', '<200'),
        ('LDL-C (calc)', '142', '[H]', 'mg/dL', '<100'),
        ('HDL Cholesterol', '54', '', 'mg/dL', '>40'),
        ('Triglycerides', '145', '', 'mg/dL', '<150'),
        ('VLDL (calc)', '22', '', 'mg/dL', '<30'),
      ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _paper,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Quest Diagnostics',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ),
                  Text(
                    'FINAL',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 5.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'LABORATORY REPORT',
                style: TextStyle(
                  color: _muted,
                  fontSize: 5.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              const Divider(height: 1, thickness: 0.8, color: _ink),
              const SizedBox(height: 4),
              const Text(
                'CLIENT: Apex Medical Group',
                style: TextStyle(
                  color: _muted,
                  fontSize: 5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              const Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Patient: TARGET: B:CHOL,TOTAL 05/19/1X',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _ink,
                        fontSize: 5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '228 [H]',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 5.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Accession: 230914XXXX   Collected: 08/26/202X',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 4.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '142 mg/dL [H]',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 5.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              const Text(
                'LIPID PANEL - STANDARD',
                style: TextStyle(
                  color: _ink,
                  fontSize: 6,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 3),
              const Divider(height: 1, thickness: 0.7, color: _hairline),
              const SizedBox(height: 3),
              const _SnippetRow(
                test: 'TEST',
                result: 'RESULT',
                flag: 'FLAG',
                units: 'UNITS',
                range: 'REFERENCE RANGE',
                header: true,
              ),
              const SizedBox(height: 2),
              const Divider(height: 1, thickness: 0.7, color: _hairline),
              for (final row in _rows) ...<Widget>[
                const SizedBox(height: 3),
                _SnippetRow(
                  test: row.$1,
                  result: row.$2,
                  flag: row.$3,
                  units: row.$4,
                  range: row.$5,
                  isFlagged: row.$3.isNotEmpty,
                ),
                const SizedBox(height: 3),
                const Divider(height: 1, thickness: 0.5, color: _hairline),
              ],
              const SizedBox(height: 6),
              const Text(
                'Quest Diagnostics   •   Page 1 of 1   •   Final result',
                style: TextStyle(
                  color: _muted,
                  fontSize: 4.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SnippetRow extends StatelessWidget {
  const _SnippetRow({
    required this.test,
    required this.result,
    required this.flag,
    required this.units,
    required this.range,
    this.header = false,
    this.isFlagged = false,
  });

  final String test;
  final String result;
  final String flag;
  final String units;
  final String range;
  final bool header;
  final bool isFlagged;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: header ? MockSourceSnippet._muted : MockSourceSnippet._ink,
      fontSize: header ? 4.5 : 5.2,
      fontWeight: header ? FontWeight.w800 : FontWeight.w600,
      height: 1.2,
    );

    return Row(
      children: <Widget>[
        Expanded(
          flex: 5,
          child: Text(
            test,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            result,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: MockSourceSnippet._ink,
              fontSize: header ? 4.5 : 5.6,
              fontWeight: isFlagged ? FontWeight.w800 : FontWeight.w600,
              height: 1.2,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            flag,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            units,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            range,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
