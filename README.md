# cdr_deathscreen: free FiveM death screen for Qbox, QBCore and ESX
> **v1.1.2, free.** Made by Cedar Scripts. Support, feedback and bug reports: https://discord.gg/N7MJxzhPAS

**[▶ Try it in your browser](https://z27mohammed.github.io/cedar-demos/deathscreen/)**, nothing to install.

A polished death screen: dimmed and blurred background, a big status line, a circular bleed-out ring and clear action hints. Not a copy of the GTA "WASTED" screen.

<p><a href="https://z27mohammed.github.io/cedar-demos/deathscreen/"><img src=".github/media/death.png" width="49%" alt="Death screen with bleed-out ring"></a> <a href="https://z27mohammed.github.io/cedar-demos/deathscreen/ar/"><img src=".github/media/death-arabic.png" width="49%" alt="Death screen with bleed-out ring, Arabic, right to left"></a></p>

*UI renders: English and Arabic. Click one to try it.*

**Want the menus, notifications and progress bars on your server to look good too?** That is Cedar UI, our paid interface kit with 6 themes: [try it in your browser](https://z27mohammed.github.io/cedar-demos/ui/).

- **Frameworks:** Qbox, QBCore, ESX (auto-detected)
- **Languages:** English, Italiano, العربية (full RTL layout), Deutsch, Français, Español, Português (Brasil), Türkçe, Polski, Nederlands. German, French, Spanish, Brazilian Portuguese, Turkish, Polish and Dutch are new. Better wording? Tell us on [Discord](https://discord.gg/N7MJxzhPAS)
- **Dependencies:** [ox_lib](https://github.com/overextended/ox_lib) only. Dispatch resources are optional and auto-detected.
- **License:** MIT, free

## Features
- **Bleed-out timer** (default 300 s) shown as a countdown ring. At zero the player is respawned automatically.
- **Hold [E] to call a medic.** Sends an alert through `ps-dispatch`, `cd_dispatch` or `qs-dispatch` (first one running). Without any of them, every on-duty EMS player gets a notification and a map blip. Shows "medic called" and how many EMS are on duty.
- **Respawn button** (or press [G]) unlocks after a delay (default 60 s), or immediately when no EMS is on duty. Respawns at the **nearest hospital** from your list and revives the player.
- **Optional respawn fee** (default 0 = nothing is charged), taken from bank or cash. It never pushes an account below zero.
- Server-side checks: the delay, the fee and the dead state are validated on the server, not trusted from the client.

## Install
**[Download cdr_deathscreen.zip](https://github.com/z27mohammed/cdr_deathscreen/releases/latest/download/cdr_deathscreen.zip)** and unpack it.

1. Drop `cdr_deathscreen` in your resources and `ensure cdr_deathscreen` **after** your framework and ox_lib.
2. Language: `setr ox:locale "en"` (or `it`, `ar`, `de`, `fr`, `es`, `pt-br`, `tr`, `pl`, `nl`) in server.cfg.
3. Keep your medical script (`qbx_medical` with `qbx_ambulancejob`, `qb-ambulancejob` or the older `esx_ambulancejob`): it still handles last stand, treatment and revives. If it draws its own death text or has its own respawn key, turn those off there, otherwise players see both. The respawn of `qbx_medical` is switched off by itself while a player is down.
   - **`qb-ambulancejob`** has no such switch: holding [E] for more than 5 seconds after bleeding out starts its own respawn. The medic call needs only 1.5 seconds.
   - **ESX with `esx_death`** (the newest `esx_ambulancejob` needs it): it brings its own full death screen on the same keys. cdr_deathscreen then stays off and says so in the server console.
4. Edit `config.lua` (hospitals, timers, fee, EMS job names).

## Config
`config.lua`:
- `BleedoutTime`, `RespawnDelay`, `RespawnIfNoEMS`
- `RespawnFee`, `FeeAccount`, `RespawnIfBroke` (free respawn when the player cannot pay)
- `Keys` (call / respawn control ids and the letters shown on screen), `CallHoldTime`, `CallCooldown`
- `EMSJobs`: job names counted as EMS (QBCore / Qbox: on duty only; ESX has no duty flag, so everyone with the job counts)
- `Dispatch`: `'auto'`, `'ps-dispatch'`, `'cd_dispatch'`, `'qs-dispatch'` or `'none'`
- `Hospitals`: list of `{ name, coords = vec4(...) }`, the nearest one is used
- `AccentColor`, `BlurBackground`, `Debug` (keep `false` in production)

## How revive works
The client resurrects the ped at the hospital (works with any setup). The server asks the framework whether the character is down (Qbox and QBCore: dead or last stand, ESX: the dead state), clears those flags and, when present, fires the framework's own revive event: `qbx_medical`, `qb-ambulancejob` or `esx_ambulancejob`.

## Changelog
**1.1.2** (2026-12-31):
- Called a medic while nobody was on duty? As soon as a medic comes on duty you can call again, and the screen says so. The pause between two calls (`Config.CallCooldown`) stays.
- ESX with the older `esx_ambulancejob`: the screen could stay for ever after a respawn, because both scripts fade the picture at the same time.
- A question the server never answers no longer blocks the keys and the respawn.

Your old `config.lua` keeps working.

**1.1.1** (2026-12-29):
- The blur behind the screen now comes from the game itself. Until now the page tried to do it, and a page cannot blur the game: you only saw it darker. `Config.BlurBackground = false` turns it off.
- Nobody on duty: calling a medic no longer says "Help is on the way".
- The ring around the timer that fills while you hold [E] starts empty at every death.

Your old `config.lua` keeps working.

**1.1.0** (2026-12-28):
- Seven new languages: Deutsch, Français, Español, Português (Brasil), Türkçe, Polski, Nederlands. Set them with `setr ox:locale`, for example `"de"` or `"pt-br"`.

Your old `config.lua` keeps working.

**1.0.2** (2026-12-27), for Qbox:
- `qbx_medical` could respawn a player past this screen, without the delay and the fee, when he held [E] for 5 seconds. Its own respawn is now off while the screen is up. Found and fixed by Keith of **Crown City RP**, where it has been running live. Thank you!

**1.0.1** (2026-12-24), please update on Qbox, QBCore and ESX:
- Respawn did not work next to `qbx_medical`, `qb-ambulancejob` or an `esx_ambulancejob` with its death animation: the server answered "You are not down". Those scripts bring the body back to life behind the animation, and we only looked at its health.
- The screen no longer flashes and restarts its timer when a medical script takes over.
- The call and respawn keys also work while a medical script blocks the controls.
- The fee no longer pushes a bank account below zero on Qbox and QBCore.
- Stays off next to `esx_death`, which has its own screen.

Your old `config.lua` keeps working.

## Notes
- The overlay uses NUI focus with keep-input, so the mouse cursor is visible and the keys still work.
- Dispatch payloads are sent as the most common format of each dispatch script. If your version expects other fields, set `Config.Dispatch = 'none'` to use the built-in alert, or tell us on Discord.

## Italiano
Schermata di morte con anello di dissanguamento, chiamata ai medici (tieni premuto **E**) e rinascita all'ospedale più vicino dopo un ritardo configurabile (subito se nessun medico è in servizio). Costo di rinascita opzionale (default 0). Lingua: `setr ox:locale "it"`. Disattiva la schermata di morte del tuo framework.

## العربية
شاشة موت مع حلقة عدّ تنازلي للنزيف، واستدعاء المسعفين (اضغط مطولاً على **E**)، والإنعاش في أقرب مستشفى بعد مهلة قابلة للتعديل (فوراً إذا لم يكن هناك مسعفون). رسوم الإنعاش اختيارية (الافتراضي 0). اللغة: `setr ox:locale "ar"`. عطّل شاشة الموت الخاصة بالفريمورك.

## More from Cedar Scripts
Cedar Scripts also makes paid scripts for Qbox, QBCore and ESX, in ten languages.

[![Cedar UI: notifications, menus, dialogs and skill checks](.github/media/cedar-ui.gif)](https://z27mohammed.github.io/cedar-demos/ui/)

*Cedar UI, UI render. Click to try every component in your browser.*

- **Free:** [cdr_fireworks](https://github.com/z27mohammed/cdr_fireworks), firework show designer with a New Year countdown. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/fireworks/)**
- **Free:** [cdr_chess](https://github.com/z27mohammed/cdr_chess), chess at a table, others can watch live. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/chess/)**
- **Free:** [cdr_boombox](https://github.com/z27mohammed/cdr_boombox), a boombox everybody nearby hears, with its own music. **[Hear it in your browser](https://z27mohammed.github.io/cedar-demos/boombox/)**
- **Free:** [cdr_chat](https://github.com/z27mohammed/cdr_chat), a chat theme with three looks and /me /do /ooc. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/chat/)**
- **Free:** [cdr_pocket](https://github.com/z27mohammed/cdr_pocket), a phone game for LB Phone and sd-phone. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/pocket/)**
- **Free:** [cdr_skyline](https://github.com/z27mohammed/cdr_skyline), an arcade cabinet game with leaderboards. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/skyline/)**
- **Free:** [cdr_loading](https://github.com/z27mohammed/cdr_loading), a loading screen you can play
- [HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro), €19.99: HUD that players rearrange by dragging, with a server default and locks. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)** · [Docs](https://github.com/z27mohammed/cdr_hud_pro-docs) · [Film](https://youtu.be/Qk31o7mzP0w)
- [Cedar UI](https://cedarscripts.gumroad.com/l/cdr-ui), €19.99: notifications, menus, dialogs, progress and 8 skill checks in 6 themes. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/ui/)** · [Docs](https://github.com/z27mohammed/cdr_ui-docs) · [Film](https://youtu.be/0Fn4ptUWkQo)
- [Cedar Arcade](https://cedar-scripts.tebex.store/package/7930388), €24.99 plus VAT: 8 original arcade games on cabinets you place, with tickets and tournaments. **[Play 2 of the games in your browser](https://z27mohammed.github.io/cedar-demos/arcade/)** · [Docs](https://github.com/z27mohammed/cdr_arcade-docs) · [Film](https://youtu.be/5OnKwcf_hT8)
- [Excavation](https://cedar-scripts.tebex.store/package/7851294), €22.99 plus VAT: co-op archaeology job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/excavation/)** · [Docs](https://github.com/z27mohammed/cdr_excavation-docs) · [Film](https://youtu.be/oGSPEJMH6-c)
- [Paparazzi](https://cedarscripts.gumroad.com/l/cdr-paparazzi), €17.99: celebrity photo job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/paparazzi/)** · [Docs](https://github.com/z27mohammed/cdr_paparazzi-docs) · [Film](https://youtu.be/LdhDZkJegWc)
- [Busking Pro](https://cedarscripts.gumroad.com/l/cdr-busking-pro), €7.99: bands, rhythm charts and a leaderboard for `cdr_busking`. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/busking/)** · [Docs](https://github.com/z27mohammed/cdr_busking_pro-docs) · [Film](https://youtu.be/WLuoBshfTTQ)

**All demos on one road:** [scroll to drive past every script](https://z27mohammed.github.io/cedar-demos/) and try it in your browser.

Cheaper together: [Interface Pack](https://cedarscripts.gumroad.com/l/cdr-interface-pack) (HUD Pro, Cedar UI) €29.99 · [Activity Pack](https://cedarscripts.gumroad.com/l/cdr-activity-pack) (Cedar Arcade, Excavation, Paparazzi, Busking Pro) €49.99 · [Cedar Complete](https://cedarscripts.gumroad.com/l/cdr-complete) (all six) €69.99

Full store: https://cedarscripts.gumroad.com

## Support
Discord: https://discord.gg/N7MJxzhPAS (#support, #bug-reports). English, Italiano, العربية.
Made by Cedar Scripts.
