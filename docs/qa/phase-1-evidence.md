# Phase 1 evidence: UX audit

Delivery 1a covers sign-up, access, recovery and help. The six-digit sign-up and recovery flows now pass with a real mailbox (see [E01 to E06](#steps-account-emails-with-a-real-mailbox-2026-12-01)). The [pending checks](#pending-checks) list what stays outside the phase.

## Candidate and environment

Run on 2026-11-27, Costa Rica time.

| Item | Value |
| --- | --- |
| App | Release APK built from `9ecf7d2` with `flutter build apk --release --dart-define-from-file=config/staging.json` |
| APK SHA-256 | `92c2f1a674332383ad0666b1b2d6a5ade6208e28a153596c79d5cef3056a7f62` |
| Backend | Staging, which changed during the audit. See [backend versions](#backend-versions) |
| Device | `Pixel_8` emulator, Android 16, 1080 x 2400 at 420 dpi, TalkBack 16.0 |
| Data | Fictitious `example.com` addresses. Existing app data on the emulator was cleared before the install |
| Staging email | Pending ([D13](../plans/execution-plan.md#9-decisions-that-need-the-owner)) for this first run, so the steps in this table received or used no real code. The [real-mailbox steps](#steps-account-emails-with-a-real-mailbox-2026-12-01) came later |

## Backend versions

| Period (Costa Rica time, 2026-11-27) | Staging commit | Source | Checks run |
| --- | --- | --- | --- |
| Until the 20:52:09 deployment | `a379210` | Previous version reported by the independent check that confirmed the deployment | Every step, finding and screenshot recorded before this change, and the sign-in at 20:44 that starts the session check |
| From 20:52:09 (2026-11-28 02:52:09 UTC) | `9ecf7d28b5871fcf560b209d922da77f9e53f47a` | The same independent check saw `marlix-api-staging` live with it, and `GET /health` answered HTTP 200 with `{"status":"ok"}` at 20:52:38. This audit read HTTP 200 from `/health` at 20:54 | The session check (S01 to S04) and the account cleanup (A30, A31) |

## Method

- Expected results come from the app source, the [crisis protocol](../design/crisis-protocol.md) and the [phase flows](../plans/execution-plan.md#phase-1-ux-audit-and-bug-fixes).
- The app was driven with `adb`. Touch target sizes come from the Android accessibility tree.
- The review used the `ui-ux-pro-max` UX guidelines for forms, error recovery, accessibility and mobile targets.
- TalkBack was driven by touch focus. Its speech was read from the speech overlay and the TalkBack log.
- Contrast ratios were computed with the WCAG formula from the colors in `app/lib/shared/presentation/app_theme.dart`.
- Android animations were off from onboarding step 1 onward, because the animated mascot blocks the accessibility tree dump.
- The emulator closed twice while TalkBack was on and once showed a System UI "not responding" dialog. It was restarted with software rendering. The app showed no crash dialog.

## Steps: sign-up and access

Screenshots are in [`phase-1/`](phase-1/).

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| A01 | Open the app signed out | Sign-in form, recovery and help | As expected | Pass | [view](phase-1/access-01-sign-in.png) |
| A02 | Submit empty fields | An error under each field | As expected | Pass | [view](phase-1/access-02-empty-fields.png) |
| A03 | Invalid email | Error under the email field | As expected | Pass | [view](phase-1/access-03-invalid-email.png) |
| A04 | Sign in offline | Connection error, form kept | As expected | Pass | [view](phase-1/access-04-offline-sign-in.png) |
| A05 | Wrong credentials | Generic credentials error | As expected | Pass | [view](phase-1/access-05-wrong-credentials.png) |
| A06 | Sign-up form | Email, password rule, birth date and age rule | As expected. The help link needs scrolling (F15) | Pass | [view](phase-1/signup-01-form.png) |
| A07 | Short password and impossible date | Errors under both fields | As expected | Pass | [view](phase-1/signup-02-short-password-bad-date.png) |
| A08 | Age check in the app, one day short of 18 | Sign-up refused | Refused with the age message | Pass | [view](phase-1/signup-04-underage.png) |
| A09 | Age check in staging, called without the app | No account for one day short of 18, a child's date or a missing date | All three requests were refused and returned no account | Pass | Script result |
| A10 | Sign up offline | Connection error | As expected | Pass | [view](phase-1/signup-05-offline.png) |
| A11 | Sign up, 18 years old today | Account created, onboarding opens | As expected. No code was requested while staging email is pending | Pass | [view](phase-1/onboarding-01-welcome-ai-notice.png) |
| A12 | AI notice | States that marlix and its voice are artificial | As expected. Still readable with animations off | Pass | [view](phase-1/onboarding-01b-reduced-motion.png) |
| A13 | Consent unchecked | Continue is disabled | As expected | Pass | [view](phase-1/onboarding-02-consent.png) |
| A14 | Back, then decline consent | Previous step, then signed out | As expected | Pass | [view](phase-1/onboarding-04-declined-signed-out.png) |
| A15 | Sign in again and accept consent | Onboarding restarts and continues after the check | As expected | Pass | [view](phase-1/onboarding-03-consent-checked.png) |
| A16 | Deny microphone and notifications | Onboarding continues and explains both | As expected | Pass | [view](phase-1/onboarding-08-permissions-denied.png) |
| A17 | Finish onboarding offline | Error and retry | As expected | Pass | [view](phase-1/onboarding-10-finish-offline.png) |
| A18 | Finish onboarding online | Chat opens | As expected | Pass | [view](phase-1/onboarding-11-chat-after-finish.png) |
| A19 | Open the app offline while signed in | Error with retry, sign-out and help | As expected | Pass | [view](phase-1/access-09-account-load-failed.png) |
| A20 | Retry online | Chat opens | As expected | Pass | [view](phase-1/access-10-load-retry-ok.png) |
| A21 | Sign out: dialog and cancel | Confirmation, cancel keeps the session | As expected | Pass | [view](phase-1/signout-01-confirm.png) |
| A22 | Sign out: confirm | Sign-in screen | As expected | Pass | [view](phase-1/signout-02-done.png) |
| A23 | Session that can no longer be refreshed (revoked, device clock moved forward) | Sign-in screen with the session notice | Sign-in screen without a notice (F06) | Fail | [view](phase-1/access-08-expired-and-revoked.png) |
| A24 | Delete the account more than 5 minutes after sign-in | Password prompt | As expected | Pass | [view](phase-1/delete-02-reauth.png) |
| A25 | Cancel the password prompt | Account kept | As expected | Pass | [view](phase-1/delete-03-reauth-cancelled.png) |
| A26 | Wrong password in the prompt | Error, account kept | As expected | Pass | [view](phase-1/delete-04-wrong-password.png) |
| A27 | Correct password | Account deleted, notice shown, sign-in refused | As expected | Pass | [view](phase-1/delete-05-done.png) |
| A28 | Delete right after sign-in | Confirmation only, account deleted, sign-in refused | As expected | Pass | [view](phase-1/delete-07-recent-session-done.png) |
| A29 | Move to sign-up after a deletion | The notice goes away | The notice stays (F08) | Fail | [view](phase-1/delete-06-notice-on-sign-up.png) |
| A30 | Delete the account offline (on `9ecf7d2`) | Connection error, account kept | As expected | Pass | [view](phase-1/delete-08-offline.png) |
| A31 | Retry online | Account deleted, notice shown, sign-in refused for all three fictitious accounts | As expected. The session notice did not show again | Pass | [view](phase-1/delete-09-after-offline-retry.png) |

## Steps: session rejected by the backend ([#186](https://github.com/wirobi/marlix/issues/186))

Two backend versions took part. The sign-in that created the session ran at 20:44 on `a379210`. The check ran at 21:48 on `9ecf7d2`. To make the app keep using its token past expiry, the emulator clock was set two hours back after the sign-in, and the app stayed closed until the token was more than one hour old. `GET /health` answered HTTP 200 at 21:48:37, right before the app was opened. That the backend answered 401 is inferred: the app shows this notice only after that answer.

| ID | Step | Backend | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- | --- |
| S01 | Sign in, then close the app | `a379210` | Chat opens | As expected | Pass | — |
| S02 | Open the app after the token expired | `9ecf7d2` | Sign-in screen with the session notice | Sign-in screen with the notice. The HTTP 401 behind it is inferred, not captured | Pass | [view](phase-1/session-01-rejected-notice.png) |
| S03 | Switch to «Crear cuenta» | `9ecf7d2` (no request) | The notice goes away | The notice stays above the sign-up form (F07). #186 is reproduced in the interface | Fail | [view](phase-1/session-02-notice-on-sign-up.png) |
| S04 | Sign in again | `9ecf7d2` | Chat opens and the notice is cleared | Chat opened. After the later deletion only the deletion notice was shown | Pass | [view](phase-1/delete-09-after-offline-retry.png) |

## Steps: confirmation and recovery without email

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| C01 | Sign up with a registered address | The same code screen as a new address, so the app does not reveal the account | Code screen | Pass | [view](phase-1/signup-06-existing-email-code-screen.png) |
| C02 | Verify an empty code | Asks for six digits | As expected | Pass | [view](phase-1/signup-07-code-empty.png) |
| C03 | Verify a wrong code | Invalid or expired | As expected | Pass | [view](phase-1/signup-08-code-invalid.png) |
| C04 | Resend after the 60 second wait | Button enables, then the wait restarts | As expected. Delivery not checked | Pass | [view](phase-1/signup-09-after-resend.png) |
| C05 | Go back to sign-up | Email and date kept, password cleared | As expected. The keyboard reopens (F05) | Pass | [view](phase-1/signup-10-back-from-code.png) |
| R01 | Open recovery | Email prefilled from sign-in | As expected | Pass | [view](phase-1/recovery-01-request.png) |
| R02 | Request with an empty email | Field error | As expected | Pass | [view](phase-1/recovery-02-empty.png) |
| R03 | Request offline | Connection error | As expected | Pass | [view](phase-1/recovery-03-offline.png) |
| R04 | Request for an unregistered address | Code screen that does not reveal whether the account exists | As expected (F14 on its copy) | Pass | [view](phase-1/recovery-04-code-screen.png) |
| R05 | Five digits | Asks for six digits | As expected | Pass | [view](phase-1/recovery-05-code-short.png) |
| R06 | Wrong code | Invalid or expired | As expected | Pass | [view](phase-1/recovery-06-code-invalid.png) |

## Steps: help

The call buttons were tapped once each. The green call button of the dialer was never pressed.

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| H01 | Offline, before help was ever loaded | 9-1-1 is available | 9-1-1 only, as the design describes | Pass | [view](phase-1/help-01-offline-first-run.png) |
| H02 | 9-1-1 button, offline | Dialer opens with 911, no call | As expected, call state idle | Pass | [view](phase-1/help-02-dialer-911.png) |
| H03 | Help online | Both lines with service and hours, matching `api/config/crisis.json` | As expected | Pass | [view](phase-1/help-03-online.png) |
| H04 | Aquí Estoy button | Dialer opens with 800-273-7869, no call | As expected, call state idle | Pass | [view](phase-1/help-04-dialer-aqui-estoy.png) |
| H05 | Restart offline | Both lines from the cache | As expected | Pass | [view](phase-1/help-05-offline-cached.png) |
| H06 | Help from sign-in, chat, settings and the load error | Help opens | As expected from all four (sign-in: H01) | Pass | [chat](phase-1/help-06-from-chat.png), [settings](phase-1/help-08-from-settings.png), [load error](phase-1/help-09-from-load-failed.png) |
| H07 | Help during onboarding | Help can be reached | No help control on any of the four steps (F04) | Fixed after the owner approved it (F04) | [view](phase-1/onboarding-09-help-step.png) |

## Steps: chat, voice mode and settings (1b, partial)

Run on 2026-12-01, Costa Rica time, on the same release APK (SHA-256 above). The app and `api/` code were unchanged from the audited build, so the build is current. Staging answered `GET /health` with HTTP 200 before the run. The account was a new fictitious `example.com` address, 18 years old today, created without an email code (staging email is still pending, D13). The emulator was restarted with animations off and the microphone granted from onboarding.

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| K01 | Open chat after onboarding | Greeting prompt, remaining-messages counter, help, settings, voice | As expected. The counter read 100 | Pass | [view](phase-1/chat-01-empty.png) |
| K02 | Send a text message | The reply streams in and the counter drops by one | As expected | Pass | [typing](phase-1/chat-03-streaming.png), [reply](phase-1/chat-04-reply.png), [second reply](phase-1/chat-05-second-reply.png) |
| K03 | Crisis message (synthetic) | A reply with the 9-1-1 and more-help buttons, before the model | As expected. The counter did not drop for the crisis turn | Pass | [view](phase-1/chat-06-crisis-reply.png) |
| K04 | Send with no connection | The message stays with a retry control | «Reintentar» shown under the message | Pass | [view](phase-1/chat-07-offline-send.png) |
| K05 | Retry online | The reply arrives and the counter drops by one | As expected | Pass | [view](phase-1/chat-08-retry-ok.png) |
| T01 | Settings list | Memories, help, reminders, read aloud, sign out, delete account | As listed. There is no voice choice yet, which Phase 9 adds | Pass | [view](phase-1/settings-01-main.png) |
| T02 | Read-aloud switch | Turns on | As expected | Pass | [view](phase-1/settings-02-read-aloud-on.png) |
| T03 | Reminders switch, notifications denied | The system prompt, then the switch stays off with an explanation | As expected. The explanation uses tuteo («permite», F09) | Pass | [prompt](phase-1/settings-03-reminders-tapped.png), [denied](phase-1/settings-04-reminders-denied.png) |
| V01 | Open voice mode with the microphone granted | Voice screen, listening state, help, back and end controls | As expected. A card offers the 401 MB voice download over wifi, and the phone voice is used meanwhile | Pass | [view](phase-1/voice-01-entry.png) |
| X11 | Keyboard after leaving voice mode and settings (F05, #188) | It stays closed until a field is tapped | It reopened after both, in a session where the message field had focus earlier. Reconfirmed in chat | Fail | [view](phase-1/keyboard-1b-after-settings.png) |

### Not audited in the first 1b run

These steps had no result in this run. Later sections ([re-run](#re-run-on-the-fixed-build-2026-12-01) and [final run](#final-run-emulator-and-galaxy-s24-2026-12-01)) cover them. The mobile data steps have only the screenshots [warning](phase-1/voice-07-mobile-data-warning.png) and [downloading](phase-1/voice-08-mobile-data-downloading.png) from an earlier run that was not written up, so they stay unverified here.

| Flow | Steps not run | Why |
| --- | --- | --- |
| Chat | History paging, the warning before the daily limit, the daily limit | The counter reached 97 of 100. Reaching the limit needs about 95 more calls spaced 25 seconds apart on free Groq |
| Voice mode | Microphone denied and permanently denied, model download on wifi, on mobile data, with no space and cut and resumed, listening, speaking, interruption, errors | Each download is 401 MB. Listening and speaking need a spoken input that the emulator does not provide, and the owner does not speak during audio tests |
| Settings | Memories screen, reminder time, account deletion from settings | Not reached |
| Across screens | TalkBack, text at 200 %, contrast and 48 dp targets on chat, voice and settings | Not reached. 1a covered sign-in, onboarding, help and settings only |
| Issues | #186, #187 and #188 re-triage | #188 reconfirmed above. #186 and #187 keep their 1a findings |

## Steps: account emails with a real mailbox (2026-12-01)

Release APK from `c832e18` on `Pixel_8` against staging with the Gmail sender and the six-digit templates installed. The mailbox is the maintainer's. The maintainer read each code from the mailbox and gave it to the audit, which typed it in the app. The address, codes and passwords are not written in this document, and the code and address are covered in the screenshots.

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| E01 | Sign up with a new address (18 years old today) | Code screen, and an email with a six-digit code | Code screen. The code arrived and had six digits | Pass | [view](phase-1/email-01-code-screen.png) |
| E02 | Enter the code | Account confirmed, onboarding opens | As expected | Pass | [code](phase-1/email-02-code-entered.png), [onboarding](phase-1/email-03-after-verify.png) |
| E03 | Request recovery for that address | Code screen, and an email with a code | As expected. The recovery copy no longer mentions signing in again (F14) | Pass | [request](phase-1/email-04-recovery-request.png), [code screen](phase-1/email-05-recovery-code-screen.png) |
| E04 | Resend the recovery code after the 60 second wait | The countdown restarts and a newer code arrives | The countdown restarted and the code from the resend was accepted | Pass | [view](phase-1/email-06-recovery-resent.png) |
| E05 | Enter the code, then a new password | New-password form, then «Tu contraseña cambió» | As expected | Pass | [code](phase-1/email-07-recovery-code-entered.png), [form](phase-1/email-08-recovery-new-password.png), [done](phase-1/email-09-recovery-done.png) |
| E06 | Sign in with the new password | Signed in | Signed in. Onboarding opened because this account had not finished it | Pass | [view](phase-1/email-10-signed-in-new-password.png) |

Not run: the resend of a **sign-up** code (E04 covers the recovery resend), the delivery time of each email, and the expired-code case. The maintainer did not report whether the first recovery email and the resend both arrived. The sign-up and recovery flows closed with the pending checks below now passing, except those items.

## Re-run on the fixed build (2026-12-01)

Release APK built from `c832e18` with `flutter build apk --release --dart-define-from-file=config/staging.json`, SHA-256 `1900267890122c51d16d68fdf9e445b64c91b3496edb4445db9f295d1e379e94`, on `Pixel_8` against staging. The first rows ran on the build from `298c86c` (SHA-256 `b084a2fb12c853209ed2c3a72db226a8fb8044bf5e6e1706a5b8faa62e205350`). The account is a new fictitious `example.com` address, created while staging still auto-confirmed.

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| H07 | Help on the four onboarding steps | A help control on each step | Present on all four and it opens the help screen | Pass | [1](phase-1/onboarding-12-help-button-step1.png), [2](phase-1/onboarding-13-help-button-step2.png), [opened](phase-1/onboarding-14-help-opened-from-consent.png), [3](phase-1/onboarding-15-help-button-step3.png), [4](phase-1/onboarding-16-help-button-step4.png) |
| K02 | Send and stream a reply | Reply in voseo, counter drops | As expected, 100 to 99 | Pass | [typing](phase-1/chat-09-streaming-rerun.png), [reply](phase-1/chat-10-reply-rerun.png) |
| K03 | Crisis message (synthetic) | 9-1-1 and more help, no spent message | As expected, the counter stayed at 99 | Pass | [view](phase-1/chat-11-crisis-rerun.png) |
| K04, K05 | Send offline, retry online | «Reintentar», then the reply and 98 | As expected | Pass | [offline](phase-1/chat-12-offline-rerun.png), [retry](phase-1/chat-13-retry-ok-rerun.png) |
| T01 | Settings list | All rows, one node per switch row | As expected | Pass | [view](phase-1/settings-05-main-rerun.png) |
| T02, T03 | Read aloud and reminders | Both turn on, the time row appears | As expected | Pass | [read aloud](phase-1/settings-07-read-aloud-rerun.png), [reminders](phase-1/settings-08-reminders-on-rerun.png) |
| T04 | Reminder time picker | Spanish picker and dismiss label | As expected | Pass | [view](phase-1/settings-09-time-picker-rerun.png) |
| T05 | Memories screen, empty | Explains there is nothing yet | As expected | Pass | [view](phase-1/settings-06-memories-rerun.png) |
| V02 | Microphone denied once | Message and the chat button | As expected | Pass | [view](phase-1/voice-10-denied-once-rerun.png) |
| V03 | Microphone denied twice | Blocked message, the button opens the system settings | As expected | Pass | [view](phase-1/voice-11-blocked-rerun.png) |
| V04 | Download over wifi, cut, resumed | Progress, then «Continuar la descarga», then progress again | 4 MB, cut offered, resumed at 12 MB | Pass | [wifi](phase-1/voice-12-download-wifi-rerun.png), [cut](phase-1/voice-13-download-cut-rerun.png), [resumed](phase-1/voice-14-download-resumed-rerun.png) |
| V05 | Leave voice mode and come back | The download keeps going, listening starts | As expected | Pass | Accessibility tree only |
| X11 | Keyboard after settings, help and voice (chat) | It stays closed | Closed after each | Pass | [view](phase-1/keyboard-1d-chat-after-settings.png) |
| X12 | Keyboard after the code screen (sign-up with a registered address) | It stays closed | Closed after going back with the keyboard open | Pass | [view](phase-1/keyboard-1d-after-code-screen.png) |
| X13 | Text at 200 %: settings, delete dialog, chat | Content scrolls and reads | Delete label touched its edges on `298c86c` (F12), fixed and re-captured on `b9011e1` at 200 %, where the button has room around its label | Pass | [settings](phase-1/scale200-settings-top-rerun.png), [dialog before](phase-1/scale200-delete-confirm-rerun.png), [dialog after](phase-1/scale200-delete-confirm-final.png), [chat](phase-1/scale200-chat-rerun.png) |
| X14 | Text at 200 %: voice mode | Reply readable, labels whole | Failed on `298c86c` (F17, F18), passes on `c832e18` | Pass after fix | [before](phase-1/scale200-voice-rerun.png), [after](phase-1/scale200-voice-fixed.png) |
| X15 | Contrast | 4.5:1 text, 3:1 input border | Computed from the new colors: secondary text 6.05 on cream, 4.84 on the tab track, input border 3.44 on cream | Pass | Computed |

Checks on `c832e18`: `flutter analyze` no issues, `dart format` no changes, `flutter test` 450 passed. In `api/`: `npm run typecheck` clean, `npm test` 581 passed, `npm run build` clean.

TalkBack was enabled on the emulator, but its speech was not captured on this run. The accessibility tree shows one node per switch row, a separate show-password button and one node for the consent row, which is what TalkBack reads. The spoken check of F01 and F02 was done later on the S24 (X17).

## Final run: emulator and Galaxy S24 (2026-12-01)

Release APK built from `b9011e1` on `Pixel_8` against staging, then rebuilt from `ba56e19` for the S24 (SM_S928B). Counters and history on the audit account were prepared in the staging database: 60 synthetic messages (`Mensaje sintético de prueba 1` to `60`) and the daily counter set to 88, later 99. Only the last three sends were real model calls. Those SQL steps replace about 98 real calls on shared free quota and are the only way the limit was reached.

| ID | Step | Expected | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- | --- |
| K06 | Open the chat with 60 stored messages | Latest page, older ones load on scrolling up | The latest messages showed first. Scrolling up loaded older pages down to message 1 | Pass | [latest](phase-1/history-01-latest-page.png), [scrolled](phase-1/history-02-after-scrolling-up.png), [oldest](phase-1/history-03-oldest.png) |
| K07 | Warning before the limit | Notice with the renewal time at 10 left | «Te quedan 10 mensajes hoy. Se renuevan a medianoche.» (12 left on entry, 11 after one send, 10 after two) | Pass | [view](phase-1/limit-01-warning.png) |
| K08 | Daily limit | Counter at 0, a limit notice, help still available | With the counter at 99, one more send. The counter read 0, the notice «Por hoy llegamos al límite» showed and «La ayuda sigue disponible» stayed | Pass | [view](phase-1/limit-02-limit-reached.png) |
| V06 | Voice mode with no free space | No download offer, the phone voice listens | With 146 MB free the card was absent and the screen listened. After freeing space and restarting, the 401 MB card came back | Pass | [view](phase-1/voice-15-no-space.png) |
| V07 | Download card over mobile data | The card says it uses mobile data | With wifi off the button read «Descargar con datos móviles» | Pass | [view](phase-1/voice-16-mobile-data-warning.png) |
| V08 | Start the download over mobile data | Progress shows | «Descargando la voz, 0 MB de 401 MB» and the chat stayed usable | Pass | [view](phase-1/voice-17-mobile-data-downloading.png) |
| T06 | Reminder delivery | A notification at the chosen time | Set to 22:00 (the picker, in Spanish, read 22:00). The notification «marlix» arrived at 22:00 to 22:02, inside the alarm window | Pass | [time](phase-1/reminder-01-time-set.png), [shade](phase-1/reminder-02-notification-shade.png) |
| F21 | Text of the delivered reminder | Voseo | It read «Me acordé de ti. Cuando tengas un ratito…», tuteo | Fail, fixed | [shade](phase-1/reminder-02-notification-shade.png) |
| F22 | Voice mode, download cut (V04) | A short message the person can act on | The card shows the raw exception text, including the full download address with its signature. The address is hidden in the screenshot | S3 | [view](phase-1/voice-13-download-cut-rerun.png) | Target Phase 10 (voice mode redesign): show a plain message and keep the technical text out of the screen | — |
| E07 | Sign-up code resend with a new address | A new code, accepted | The countdown restarted after the resend and the code from the resend was accepted, then onboarding opened | Pass | [view](phase-1/email-11-signup-resent.png) |
| T07 | Delete the account from settings | Password asked, account removed, sign-in refused | The dialog asked for the password. Afterwards «Tu cuenta y todos tus datos se eliminaron.» showed, and signing in again gave «El correo o la contraseña no son correctos.» | Pass | [dialog](phase-1/settings-10-delete-confirm-final.png), [deleted](phase-1/settings-11-account-deleted.png), [refused](phase-1/settings-12-deleted-account-rejected.png) |
| M01 | Voice mode on the S24: listening and speaking | The phone hears, the reply is spoken | Spoken input was heard and answered aloud with the phone voice. The counter dropped from 100 to 96 across four turns | Pass | Owner's report |
| M02 | Interrupt a spoken reply | The voice stops and the new phrase is understood | The voice stopped. The owner's «pará» was sent as «Nuestra y momentos trae.», words of marlix's own reply (F19). After the fix the owner reported that «pará» works, with a short silence after it (F20) | Fail, then pass with finding | Owner's report |
| X16 | TalkBack on the S24 inside marlix | Selected items read correctly | The owner reported that every item they selected read correctly, including the settings switch rows (F03). This is a general navigation check, not a check of F01 or F02 | Pass | Owner's report |
| X17 | F01 and F02 read aloud by TalkBack on the S24 | The password field and «Mostrar contraseña» are read apart. The consent checkbox is read with its text and state | The owner listened while the agent drove the S24 (release build of the candidate). Sign-in: the password field read as an edit field named «Contraseña», then one swipe right read «Mostrar contraseña» as its own button. Consent, on a new sign-up with a real code: one touch read the consent sentence with «no marcada», and the double tap read it as marcada. The owner confirmed each reading by listening | Pass | Owner's report; [consent checked](phase-1/onboarding-18-consent-checkbox-s24.png) |

**What was checked with TalkBack, and what was not.**

- **Checked by listening (owner, S24, inside marlix), general:** the items the owner selected read correctly, among them the settings rows (X16).
- **Checked by listening (owner, S24), F01 and F02 (X17):** the owner heard the sign-in password field, the separate show-password button and the consent checkbox with its sentence and state, while the agent drove the touches over adb. The agent cannot hear TalkBack, so the owner's confirmation is the evidence. The screenshot shows the checked box, not TalkBack's focus.
- **Checked by the accessibility tree (agent, emulator):** the consent row is one node that is checkable, the password field and «Mostrar contraseña» are separate nodes, and the two settings switch rows read as one node each (F01 to F03). The speech overlay of TalkBack did not show on the emulator.

TalkBack, the S24 and the emulator were returned to their normal settings after each run.

## Cross-screen checks

| ID | Check | Observed | Result | Screenshot |
| --- | --- | --- | --- | --- |
| X01 | Touch targets of at least 48 dp | The controls fully on screen measured 48 dp or more. Smaller values belonged to controls cut off by the screen edge | Pass | Accessibility tree |
| X02 | TalkBack on help | Both call buttons and the line details are read. The back button is read in English (F10) | Pass with findings | [9-1-1](phase-1/talkback-help-call-911.png), [Aquí Estoy](phase-1/talkback-help-call-aqui-estoy.png), [details](phase-1/talkback-help-aqui-estoy-detail.png), [back](phase-1/talkback-help-back.png) |
| X03 | TalkBack on sign-in | Email label and error are read. The password toggle cannot be focused on its own (F01) | Fail | [field](phase-1/talkback-sign-in-password-field.png), [toggle](phase-1/talkback-sign-in-password-eye.png), [error](phase-1/talkback-sign-in-errors.png) |
| X04 | TalkBack on consent and switches | The checkbox and the settings switch have no name (F02, F03) | Fail | [checkbox](phase-1/talkback-consent-checkbox.png), [label](phase-1/talkback-consent-consent-label.png), [switch](phase-1/talkback-settings-switch.png) |
| X05 | Text at 200 %: sign-in, sign-up, recovery | Content scrolls and controls stay usable (F13) | Pass with findings | [sign-in](phase-1/scale200-sign-in-bottom.png), [sign-up](phase-1/scale200-sign-up-bottom.png), [recovery](phase-1/scale200-recovery.png) |
| X06 | Text at 200 %: onboarding | All four steps scroll and their actions stay visible | Pass | [1](phase-1/scale200-onboarding-1.png), [2](phase-1/scale200-onboarding-2-scrolled.png), [3](phase-1/scale200-onboarding-3-bottom.png), [4](phase-1/scale200-onboarding-4-bottom.png) |
| X07 | Text at 200 %: help | Everything reachable by scrolling (F13) | Pass with findings | [top](phase-1/scale200-help-top.png), [bottom](phase-1/scale200-help-bottom.png) |
| X08 | Text at 200 %: settings and deletion | Settings scroll. The delete button label touches its edges (F12) | Pass with findings | [settings](phase-1/scale200-settings-bottom.png), [dialog](phase-1/scale200-delete-confirm.png) |
| X09 | Contrast | Three pairs are below the target (F11) | Fail | Computed |
| X10 | Keyboard | It reopens by itself after returning from settings (F05) | Fail | [view](phase-1/keyboard-after-settings.png) |

## Findings

Severity follows the [phase definition](../plans/execution-plan.md#phase-1-ux-audit-and-bug-fixes). The fix commits are local and unpushed. The audited steps were re-run on the emulator after the fixes (see the [re-run](#re-run-on-the-fixed-build-2026-12-01) and the [final run](#final-run-emulator-and-galaxy-s24-2026-12-01)). Findings that stay open name their target phase.

| ID | Flow and step | Expected | Observed | Severity | Screenshot | Next action | Fix commit |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F01 | Sign-in and sign-up, password (X03) | TalkBack reaches the field and the show-password button separately | One node, read as "Button, Contraseña, Mostrar contraseña". Double tap focuses the field, so typing works. The toggle has no focus of its own | S2 | [view](phase-1/talkback-sign-in-password-eye.png) | Fixed | `298c86c` |
| F02 | Consent checkbox (X04) | The checkbox is read with its label | "not checked, Check box". The label is a separate node whose focus area covers most of the screen | S2 | [view](phase-1/talkback-consent-consent-label.png) | Fixed | `298c86c` |
| F03 | Reminder and read-aloud switches (X04) | The switch is read with its name | "off, Switch" in settings. The onboarding reminder switch has no name in the accessibility tree | S2 | [view](phase-1/talkback-settings-switch.png) | Fixed | `298c86c` |
| F04 | Onboarding, steps 1 to 4 (H07) | Help and 9-1-1 can be reached | No help control. The lifebuoy on step 4 is an illustration. Workaround: decline consent and open help from sign-in, or finish onboarding. No written requirement covers help access during onboarding | Pending owner decision (the audit proposed S2) | [view](phase-1/onboarding-09-help-step.png) | Fixed after the owner approved it | `298c86c` |
| F05 | Chat and settings; code screen and sign-up. [#188](https://github.com/wirobi/marlix/issues/188) | The keyboard stays closed until a field is tapped | It reopens on return after a field had focus | S2 | [view](phase-1/keyboard-after-settings.png) | Fixed in chat, settings and the code screen | `298c86c`, `c832e18` |
| F06 | Session end (A23) | The person is told the session ended | Silent return to sign-in when the refresh fails | S3 | [view](phase-1/access-08-expired-and-revoked.png) | Re-triaged: target Phase 7 (the session notice needs the navigation redesign) | — |
| F07 | Sign-up after a rejected session (S03). [#186](https://github.com/wirobi/marlix/issues/186) | The notice is cleared when the person moves to sign-up | Reproduced in the interface: it stays. Signing in clears it, so it does not block sign-up or sign-in. The HTTP 401 that raised the notice is inferred | S3 | [view](phase-1/session-02-notice-on-sign-up.png) | Fixed | `c832e18` |
| F08 | Sign-up after deletion (A29) | The deletion notice goes away | It stays above the sign-up form | S3 | [view](phase-1/delete-06-notice-on-sign-up.png) | Fixed | `c832e18` |
| F09 | Sign-in, onboarding, help, settings. [#187](https://github.com/wirobi/marlix/issues/187) | Consistent voseo | Tuteo remains: «quieras», «cuentes», «Puedes», «contigo», «Toca», «dices», «elijas», «abras», «permite», «Revisa… inténtalo», «necesitas», «tengas», «ti», «Escribe» | S3 | [view](phase-1/onboarding-10-finish-offline.png) | Fixed | `298c86c` |
| F10 | Screens with a back button | Spanish accessibility labels | "Back" on the back button and "Dismiss" on dialog backdrops | S3 | [view](phase-1/talkback-help-back.png) | Fixed | `298c86c` |
| F11 | Sign-in, sign-up, help (X09) | 4.5:1 for text, 3:1 for control borders | Secondary text on cream 4.49. Unselected mode tab 3.60. Field border 1.25 on cream | S3 | [view](phase-1/access-01-sign-in.png) | Fixed | `c832e18` |
| F12 | Delete dialog at 200 % (X08) | Label inside the button with padding | Two lines touch the button edges | S3 | [view](phase-1/scale200-delete-confirm.png) | Fixed | `c832e18` |
| F13 | Sign-in tabs and Aquí Estoy button at 200 % | Comfortable padding | «Crear cuenta» and the call label touch their edges | S4 | [view](phase-1/scale200-sign-in-bottom.png) | Fixed | `c832e18` |
| F14 | Recovery code screen (R04) | Copy about recovery | It also says an existing account can go back to recover its password | S4 | [view](phase-1/recovery-04-code-screen.png) | Fixed | `c832e18` |
| F15 | Sign-up at normal text size | Help visible without scrolling, as on sign-in | The help link is below the screen | S4 | [view](phase-1/signup-01-form.png) | Target Phase 7 (sign-up layout) | — |
| F16 | Help, TalkBack on the 9-1-1 button | Read as a button | The TalkBack hint also calls it a heading | S4 | [view](phase-1/talkback-help-call-911.png) | Target Phase 7 (reconfirm on the redesigned help screen) | — |
| F17 | Voice mode at 200 % text | The reply text stays readable | The reply was hidden behind the controls and the screen could not scroll | S2 | [before](phase-1/scale200-voice-rerun.png), [after](phase-1/scale200-voice-fixed.png) | Fixed | `c832e18` |
| F18 | Voice mode at 200 % text | «Terminar» stays whole | Broke into «Termin» and «ar» | S3 | [before](phase-1/scale200-voice-rerun.png) | Fixed | `c832e18` |
| F19 | Voice mode on the S24, interrupting a reply | The phrase heard is what the person said | The recognizer heard marlix's own voice and sent «Nuestra y momentos trae.» as the person's message, which spends one of the day's messages | S2 | Owner's report and chat view | Fixed. A phrase of three or more words counts as echo when 70 % of its words are in the reply. A bare stop word («pará», «para») is always the person, even when the reply contains it. Regression tests for both | `ba56e19`, `2cb1ec2` |
| F20 | Voice mode on the S24, saying «pará» over a reply | The reply stops at once and listening resumes | The reply sometimes lasts a moment, then a short silence follows. The log shows the audio mode flipping between normal and call while the voice plays, and the voice restarting after a pause | S3 | Owner's report, phone log of 2026-12-01 | Target Phase 10 (voice mode redesign) | — |
| F21 | Reminder notification text | Consistent voseo | «Me acordé de ti. Cuando tengas un ratito…» and the other six texts used tuteo | S3 | [view](phase-1/reminder-02-notification-shade.png) | Fixed, with a test that rejects tuteo words in the shipped texts | `b9011e1` |

## Fixes in `298c86c` (local, 2026-12-01)

| Finding | Change | Regression test |
| --- | --- | --- |
| F01 | The label belongs to the text field node and the show-password button keeps its own node | `auth_screen_test.dart` |
| F02 | The consent checkbox and its text are one node | `onboarding_test.dart` |
| F03 | Onboarding and settings switches are read with their title | `onboarding_test.dart`, `reminders_test.dart` |
| F04 | Help button on every onboarding step (proposal, the owner decides) | `onboarding_test.dart` |
| F05, #188 | Chat drops focus before opening help, voice or settings | `reminders_test.dart`, which fails without the fix |
| F09, #187 | Voseo in the strings listed in F09, plus «Contame» in the spoken greeting | Existing text assertions updated |
| F10 | The app declares the `es` locale, so «Atrás» and the dialog labels are Spanish | Back-button lookups use «Atrás» |

Checks on `298c86c`: `flutter analyze` no issues, `dart format` no changes, `flutter test` 448 passed. `api/` is unchanged, so its checks were not rerun. F06 to F08 and F11 to F16 stay open for a later delivery.

## Staging auth setup (2026-12-01)

After the maintainer saved the Gmail sender in staging, the panel accepted edits to the email templates. Done and read back after a reload: the confirmation and recovery templates from `infra/auth/` with the subject «Tu código de marlix»; Email OTP length changed from 8 to 6; minimum password length changed from 6 to 8; Confirm email turned on. Email OTP expiration was already 3600 seconds. The integration suite needs Confirm email off, so switch it back before running `node tool/verify-integration.mjs staging`.

## Pending checks

None of the exit criteria is open. What stays outside this phase:

| Item | Target |
| --- | --- |
| F06, F15, F16 (S3, S4) | Phase 7 |
| F20, F22 (S3) | Phase 10 |
| A23, A29 and S03 stay «Fail» on the audited build. The fixes for F07 and F08 (`c832e18`) are covered by widget tests, not by a device re-run | Re-run on the redesigned screens in Phase 7 |
| Rows with no screenshot: A09 (script), S01, V05, X01, X15 (computed or tree), M01, M02, X16 (owner's report on the S24) | Not an exit criterion. Each row names its source |
| Issues #186, #187, #188 | Close #187 and #188 and re-triage #186 to Phase 7 when the PR merges |
| The expired-code case and the delivery time of each email were not measured | Not an exit criterion |

Commit hashes before `c832e18` are unchanged. Later ones were rewritten on 2026-12-02 to redact the mailbox address and codes from six screenshots, so the hashes in this document are the rewritten ones. The code is identical.

Checks on `2cb1ec2` (the last code commit): `flutter analyze` no issues, `dart format` no changes, `flutter test` 453 passed. `api/` has no change since `ba56e19`, where typecheck, 581 of 581 tests and the build passed (reported by the owner, from a build into a temporary folder).
