import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/business_models.dart';
import 'package:pokopay/features/stores/presentation/pricing_sheet.dart';
import 'package:pokopay/l10n/generated/app_localizations.dart';
import 'dart:ui';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('terminal fees parse leniently from the terminals endpoint', () {
    final t = TerminalResponse.fromJson({
      'tid': 'T1',
      'fees': {
        'feeType': 'TIERED',
        'tiers': [
          {'from': 0, 'to': '5000', 'percentage': '0.75'},
          {'from': 5000.01, 'to': null, 'percentage': 0.5},
        ],
      },
    });
    expect(t.fees!.tiers, hasLength(2));
    expect(t.fees!.tiers.first.to, 5000);
    expect(TerminalResponse.fromJson({'tid': 'T2'}).fees, isNull);
  });

  test('lowestRate across percentage and tiered terminals', () {
    expect(
      lowestRate(const [
        TerminalResponse(
          fees: TerminalFees(feeType: 'PERCENTAGE', percentage: 1),
        ),
        TerminalResponse(
          fees: TerminalFees(
            feeType: 'TIERED',
            tiers: [
              FeeTierInfo(percentage: 0.75),
              FeeTierInfo(percentage: 0.5),
            ],
          ),
        ),
        TerminalResponse(fees: TerminalFees(feeType: 'FLAT', flatFee: 100)),
        TerminalResponse(),
      ]),
      0.5,
    );
    expect(lowestRate(const [TerminalResponse()]), isNull);
  });

  test('describeFees in plain language', () {
    expect(formatRate(0.5), '0.5%');
    expect(formatRate(1), '1%');
    expect(
      describeFees(
        const TerminalFees(
          feeType: 'PERCENTAGE',
          percentage: 0.5,
          capAmount: 2000,
        ),
        l10n,
      ).single,
      allOf(contains('0.5% per sale'), contains('capped at')),
    );
    expect(
      describeFees(
        const TerminalFees(feeType: 'FLAT', flatFee: 50),
        l10n,
      ).single,
      contains('per sale'),
    );
    final tiers = describeFees(
      const TerminalFees(
        feeType: 'TIERED',
        tiers: [
          FeeTierInfo(from: 0, to: 5000, percentage: 0.75),
          FeeTierInfo(from: 5001, percentage: 0.5),
        ],
      ),
      l10n,
    );
    expect(tiers.last, allOf(contains('and above'), endsWith('0.5%')));
    expect(describeFees(const TerminalFees(feeType: 'NONE'), l10n), [
      'No fees',
    ]);
  });

  test('a cap shows on flat and tiered fees too; NONE is no fees', () {
    expect(
      describeFees(
        const TerminalFees(feeType: 'FLAT', flatFee: 100, capAmount: 2000),
        l10n,
      ),
      hasLength(2),
    );
    final tiered = describeFees(
      const TerminalFees(
        feeType: 'TIERED',
        capAmount: 2000,
        tiers: [FeeTierInfo(from: 0, to: 5000, percentage: 0.75)],
      ),
      l10n,
    );
    expect(tiered.last, startsWith('Capped at'));
    expect(describeFees(const TerminalFees(feeType: 'NONE'), l10n), [
      l10n.feeNone,
    ]);
  });
}
