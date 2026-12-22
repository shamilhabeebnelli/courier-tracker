# courier-tracker

A Telegram bot that reads Indian courier tracking and answers in plain words. It is written in
[moss](https://github.com/shamilhabeebnelli/moss), so the bot, the parsers and the HTTP calls are all
moss code, with nothing else in the box.

Send it a tracking number. It works out the courier from the shape of the number, asks when it cannot,
and answers with the current status, the expected date and the scans behind it. Under the answer there is
one button, "Tell me when it moves". Tap it and the bot checks that parcel every 15 minutes, messages you
when a new scan appears, and stops once the parcel is delivered or on its way back to the seller.

## Couriers it reads

| Courier | Where the answer comes from |
| --- | --- |
| Delhivery | the feed delhivery.com's own tracking page calls. It wants an `Origin` header and nothing else: no token, no login. |
| Blue Dart | the read-only result page. The search form has a captcha, that page does not. |
| Ekart | the website's own JSON feed. The page hands out a session token and cookies first and the bot carries them into that one lookup. |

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

## Running it

Put this folder inside a moss checkout as `app/`, then:

```
node bin/moss.js app/bot.moss
```

`BOT_TOKEN` is the token @BotFather gives you. `WATCH_MINUTES` changes the watch interval; it defaults to
15 and never drops below 5, because these are other people's servers.

The Dockerfile clones moss at the commit this was tested with, so the image builds with nothing installed
by hand.

## Watching

Watches live in memory. A restart clears them, and the bot says so the moment you add one: the button
under the old message still works, so one tap puts the parcel back on watch.

moss has no file builtins yet. Once it grows `read_file`, `write_file` and `append_file`, the list can go
to disk and survive a restart without anyone tapping again.

## What is where

```
bot.moss              the Telegram loop, commands and buttons
lib/couriers.moss     the courier list, number shapes, which one to try
lib/delhivery.moss    the Delhivery feed and its wording
lib/bluedart.moss     the Blue Dart page and its wording
lib/ekart.moss        the Ekart session, feed and wording
lib/parcels.moss      everything the bot says
lib/watches.moss      the watch list
lib/watcher.moss      one sweep over the watches that are due
lib/kit.moss          dates, text, cookies
tools/check.moss      a live check against real numbers
```

## Tests

```
moss test
```

The tests cover the three parsers against saved replies, the number shapes, the India date conversion and
the watch list. They do not touch the network.

`tools/check.moss` does touch the network and is the one to run when a courier changes something:

```
NUMBERS=34812020282532,78055328330 node bin/moss.js app/tools/check.moss
```

## Licence

GPL-3.0-or-later, the same as moss.
