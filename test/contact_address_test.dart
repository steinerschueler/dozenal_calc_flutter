// Contact address: the feedback mail and the legal texts point to the shared
// contact address, and the subject starts with the untranslated app name so
// incoming mail can be sorted per app. A wrong address would go unnoticed
// until a user's mail bounces or lands in the wrong place.

import 'dart:io';

import 'package:dozenal_calc_flutter/feedback_dialog.dart';
import 'package:dozenal_calc_flutter/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _address = 'contact@weltanschauung.app';
const _prefix = 'DOZENAL CALC: ';
const _mailtoWithPrefix = 'mailto:$_address?subject=DOZENAL%20CALC%3A%20';

void main() {
  test('feedback mail goes to the contact address with the app prefix in '
      'every locale', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final tag = locale.toLanguageTag();
      final l = lookupAppLocalizations(locale);
      final uri = buildFeedbackMailUri(
        subject: l.feedbackMailSubject,
        body: 'body',
      );
      expect(uri.scheme, 'mailto', reason: tag);
      expect(uri.path, _address, reason: tag);
      final subject = uri.queryParameters['subject']!;
      expect(subject, startsWith(_prefix), reason: tag);
      // The prefix already names the app, the translated rest must not repeat it.
      expect(
        subject.substring(_prefix.length),
        isNot(contains('Dozenal Calc')),
        reason: tag,
      );
    }
  });

  test('every legal text links the contact address with the subject prefix '
      'and no longer names the old address', () {
    final files = Directory('legal')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.md') || f.path.endsWith('.html'))
        .toList();
    // Three legal texts per language: privacy policy (md, html) and license.
    expect(files, hasLength(3 * AppLocalizations.supportedLocales.length));
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(text, contains(_mailtoWithPrefix), reason: file.path);
      expect(
        text,
        isNot(contains('dozenal@weltanschauung.app')),
        reason: file.path,
      );
    }
  });
}
