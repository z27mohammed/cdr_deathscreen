# cdr_deathscreen: free FiveM death screen for Qbox, QBCore and ESX
> **v1.0.0, free.** Made by Cedar Scripts. Support, feedback and bug reports: https://discord.gg/N7MJxzhPAS

A polished death screen: dimmed and blurred background, a big status line, a circular bleed-out ring and clear action hints. Not a copy of the GTA "WASTED" screen.

<p><img src=".github/media/death.png" width="49%" alt="Death screen with bleed-out ring"> <img src=".github/media/death-arabic.png" width="49%" alt="Death screen with bleed-out ring, Arabic, right to left"></p>

*UI renders: English and Arabic.*

- **Frameworks:** Qbox, QBCore, ESX (auto-detected)
- **Languages:** English, Italiano, العربية (full RTL layout)
- **Dependencies:** [ox_lib](https://github.com/overextended/ox_lib) only. Dispatch resources are optional and auto-detected.
- **License:** MIT, free

## Features
- **Bleed-out timer** (default 300 s) shown as a countdown ring. At zero the player is respawned automatically.
- **Hold [E] to call a medic.** Sends an alert through `ps-dispatch`, `cd_dispatch` or `qs-dispatch` (first one running). Without any of them, every on-duty EMS player gets a notification and a map blip. Shows "medic called" and how many EMS are on duty.
- **Respawn button** (or press [G]) unlocks after a delay (default 60 s), or immediately when no EMS is on duty. Respawns at the **nearest hospital** from your list and revives the player.
- **Optional respawn fee** (default 0 = nothing is charged), taken from bank or cash.
- Server-side checks: the delay, the fee and the dead state are validated on the server, not trusted from the client.

## Install
**[Download cdr_deathscreen.zip](https://github.com/z27mohammed/cdr_deathscreen/releases/latest/download/cdr_deathscreen.zip)** and unpack it.

1. Drop `cdr_deathscreen` in your resources and `ensure cdr_deathscreen` **after** your framework and ox_lib.
2. Language: `setr ox:locale "en"` (or `it`, `ar`) in server.cfg.
3. **Turn off your framework's own death screen / respawn** (qbx_medical or qb-ambulancejob death handling, esx_ambulancejob death screen) so the two do not fight. Keep the medical resource itself for treatment and revives.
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
The client resurrects the ped at the hospital (works with any setup). The server also clears the framework's dead flags and, when present, fires the framework's own revive event: `qbx_medical`, `qb-ambulancejob` or `esx_ambulancejob`.

## Notes
- The overlay uses NUI focus with keep-input, so the mouse cursor is visible and the keys still work.
- Dispatch payloads are sent as the most common format of each dispatch script. If your version expects other fields, set `Config.Dispatch = 'none'` to use the built-in alert, or tell us on Discord.

## Italiano
Schermata di morte con anello di dissanguamento, chiamata ai medici (tieni premuto **E**) e rinascita all'ospedale più vicino dopo un ritardo configurabile (subito se nessun medico è in servizio). Costo di rinascita opzionale (default 0). Lingua: `setr ox:locale "it"`. Disattiva la schermata di morte del tuo framework.

## العربية
شاشة موت مع حلقة عدّ تنازلي للنزيف، واستدعاء المسعفين (اضغط مطولاً على **E**)، والإنعاش في أقرب مستشفى بعد مهلة قابلة للتعديل (فوراً إذا لم يكن هناك مسعفون). رسوم الإنعاش اختيارية (الافتراضي 0). اللغة: `setr ox:locale "ar"`. عطّل شاشة الموت الخاصة بالفريمورك.

## More from Cedar Scripts
Cedar Scripts also makes paid scripts for Qbox, QBCore and ESX, in English, Italian and Arabic.

[![Cedar UI: notifications, menus, dialogs and skill checks](.github/media/cedar-ui.gif)](https://z27mohammed.github.io/cedar-demos/ui/)

*Cedar UI, UI render. Click to try every component in your browser.*

- **Free:** [cdr_loading](https://github.com/z27mohammed/cdr_loading), a loading screen you can play
- [HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro), €19.99: HUD that players rearrange by dragging, with a server default and locks. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/hud-pro/)**
- [Cedar UI](https://cedarscripts.gumroad.com/l/cdr-ui), €19.99: notifications, menus, dialogs, progress and 8 skill checks in 6 themes. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/ui/)**
- [Cedar Arcade](https://cedarscripts.gumroad.com/l/cdr-arcade), €24.99: 8 original arcade games on cabinets you place, with tickets and tournaments. **[Play 2 of the games in your browser](https://z27mohammed.github.io/cedar-demos/arcade/)**
- [Excavation](https://cedarscripts.gumroad.com/l/cdr-excavation), €22.99: co-op archaeology job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/excavation/)**
- [Paparazzi](https://cedarscripts.gumroad.com/l/cdr-paparazzi), €17.99: celebrity photo job. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/paparazzi/)**
- [Busking Pro](https://cedarscripts.gumroad.com/l/cdr-busking-pro), €7.99: bands, rhythm charts and a leaderboard for `cdr_busking`. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/busking/)**

Full store: https://cedarscripts.gumroad.com

## Support
Discord: https://discord.gg/N7MJxzhPAS (#support, #bug-reports). English, Italiano, العربية.
Made by Cedar Scripts.
