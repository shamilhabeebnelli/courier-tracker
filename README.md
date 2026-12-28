# courier-tracker

A Telegram bot that reads Indian courier tracking and answers in plain words. It is written in
[moss](https://github.com/shamilhabeebnelli/moss), so the bot, the parsers and the HTTP calls are all
moss code, with nothing else in the box.

Send it a tracking number, or the courier's own tracking link. It works out the courier from the shape of the number, asks when it cannot,
and answers with the current status, the expected date and the scans behind it. Under the answer there is
one button, "Tell me when it moves". Tap it and the bot checks that parcel every 15 minutes, messages you
when a new scan appears, and stops once the parcel is delivered or on its way back to the seller.

## Couriers it reads

| Courier | Where the answer comes from |
| --- | --- |
| Delhivery | the feed delhivery.com's own tracking page calls. It wants an `Origin` header and nothing else: no token, no login. |
| Blue Dart | the read-only result page. The search form has a captcha, that page does not. |
| Ekart | the website's own JSON feed. The page hands out a session token and cookies first and the bot carries them into that one lookup. |
| TrackOn | the reply to their own tracking form. The bot checks the requested AWB and reads the current status, expected date and scan rows from the returned page. Scan timestamps are shown exactly as TrackOn writes them because the page does not label a timezone; unexpected page shapes return an unreadable-page message rather than a guessed status. |

## Couriers it does not read

| Courier | What is in the way |
| --- | --- |
| DTDC | the app feed answers every number with a generic failure, and the website wants a six letter picture code |
| India Post, Speed Post | a captcha sits in front of the result and the site rate-limits |
| XpressBees | the consumer API wants a recaptcha, and most parcels also want a phone OTP |
| Amazon | tracking lives inside your own orders page, behind a login |
| Shadowfax | the tracker wants an account token |
| Ecom Express | the API wants a merchant login |

Send one of those numbers and the bot says what is in the way and links the courier's own page. It does
not guess a status to fill the gap.

A twelve digit number could be Delhivery's or TrackOn's, so the bot asks which one with a button each
instead of picking. A TrackOn link names the service, so a link skips that question.

## Running it

Put this folder inside a moss checkout as `app/`, then:

```
node bin/moss.js app/bot.moss
```

`BOT_TOKEN` is the token @BotFather gives you. `WATCH_MINUTES` changes the watch interval; it defaults to
15 and never drops below 5, because these are other people's servers. `WATCH_FILE` is where the watch list
is kept, `watches.json` by default.

The Dockerfile clones moss at the commit this was tested with, so the image builds with nothing installed
by hand.

## Watching

Watches are written to a file, so a restart picks them up again. `WATCH_FILE` sets the path and defaults
to `watches.json` in the working directory; point it at a mounted volume if the file has to outlive the
machine and not only the process. If the write fails, the bot keeps the list in memory and tells you when
you add one that a restart will clear it.

## What is where

```
bot.moss              the Telegram loop, commands and buttons
lib/couriers.moss     the courier list, number shapes, which one to try
lib/delhivery.moss    the Delhivery feed and its wording
lib/bluedart.moss     the Blue Dart page and its wording
lib/ekart.moss        the Ekart session, feed and wording
lib/trackon.moss      the TrackOn form post and its answer
lib/parcels.moss      everything the bot says
lib/watches.moss      the watch list
lib/watcher.moss      one sweep over the watches that are due
lib/kit.moss          dates, text, cookies
tools/check.moss      a live check against real numbers
tools/state.moss      writes the watch file and reads it back
```

## Tests

```
moss test
```

The tests cover four parsers against saved replies, the number shapes, the India date conversion and
the watch list. They do not touch the network. The TrackOn success test uses a synthetic example based on the page structure, with no parcel-specific data in the repo.

`moss test` runs without a file system, so the tests check the memory side of the watch list. The file
round trip is `tools/state.moss`: run it twice and the second run prints the watch the first one wrote.

```
WATCH_FILE=/tmp/watches.json node bin/moss.js app/tools/state.moss
```

`tools/check.moss` does touch the network and is the one to run when a courier changes something:

```
NUMBERS=34812020282532,78055328330 node bin/moss.js app/tools/check.moss
```

## Licence

GPL-3.0-or-later, the same as moss.
