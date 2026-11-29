import 'package:flutter/material.dart';

class MockLabReport extends StatelessWidget {
  const MockLabReport({super.key});

  static const Color _ink = Color(0xFF111111);
  static const Color _muted = Color(0xFF5C5C5C);
  static const Color _hairline = Color(0xFFD8D8D8);

  static const List<(String, String, String)> _markers =
      <(String, String, String)>[
        ('WBC Count', '6.8 x10^9/L', '4.0 – 11.0'),
        ('Hemoglobin', '13.2 g/dL', '12.0 – 15.5'),
        ('Hematocrit', '41 %', '36 – 46'),
        ('Platelets', '235 x10^9/L', '150 – 450'),
        ('Glucose (F)', '95 mg/dL', '70 – 100'),
        ('Sodium', '139 mEq/L', '135 – 145'),
      ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 240,
          height: 320,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'LABORATORY REPORT',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          height: 1.1,
                        ),
                      ),
                    ),
                    Text(
                      'FINAL',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 16,
                      height: 16,
                      alignment: Alignment.center,
                      color: _ink,
                      child: const Text(
                        'C',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'CAREX',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'DIAGNOSTICS',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 4.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          'Dr. A. Khan',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 6.5,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          'REPORT STATUS: FINAL',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 4.5,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                const Divider(height: 1, thickness: 1, color: _ink),
                const SizedBox(height: 5),
                const Text(
                  'PATIENT: SARAH JOHNSON   •   ID: 8821907',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 5.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'DOB: 08/12/1991   •   COLLECTED: 08/28/2026',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 5,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: <Widget>[
                    const Text(
                      'HEMATOLOGY',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 7,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        height: 1.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'COMPLETE BLOOD COUNT',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 4.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Divider(height: 1, thickness: 0.8, color: _hairline),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    const Expanded(
                      flex: 4,
                      child: Text(
                        'TEST',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 4.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Expanded(
                      flex: 3,
                      child: Text(
                        'RESULT',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 4.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Expanded(
                      flex: 4,
                      child: Text(
                        'REFERENCE RANGE',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 4.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                for (final marker in _markers) ...<Widget>[
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      Expanded(
                        flex: 4,
                        child: Text(
                          marker.$1,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 5.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          marker.$2,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 5.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          marker.$3,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Divider(height: 0.8, thickness: 0.5, color: _hairline),
                ],
                const Spacer(),
                const Divider(height: 1, thickness: 0.8, color: _hairline),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const _Barcode(),
                        const SizedBox(height: 2),
                        Text(
                          '8821907-CBC',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 4,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.qr_code_2_rounded, size: 30, color: _ink),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'REPORT STATUS: FINAL   •   PAGE 1 OF 2',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 4,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Barcode extends StatelessWidget {
  const _Barcode();

  static const List<int> _widths = <int>[
    2,
    1,
    3,
    1,
    1,
    2,
    3,
    1,
    2,
    1,
    1,
    3,
    2,
    1,
    3,
    1,
    2,
    2,
    1,
    3,
    1,
    1,
    2,
    3,
    1,
    2,
    1,
    2,
    3,
    1,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final width in _widths) ...<Widget>[
            Container(width: width.toDouble(), color: MockLabReport._ink),
            const SizedBox(width: 1.4),
          ],
        ],
      ),
    );
  }
}
