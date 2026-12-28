Config = {}

-- Language comes from ox_lib: `setr ox:locale "en"` in server.cfg. There are "en", "it", "ar", "de", "fr", "es", "pt-br", "tr", "pl", "nl".

Config.Debug = false

Config.BleedoutTime = 300           -- seconds until the player bleeds out (auto-respawn at the nearest hospital)
Config.RespawnDelay = 60            -- seconds before the Respawn button unlocks
Config.RespawnIfNoEMS = true        -- unlock the Respawn button immediately when no EMS is on duty

Config.RespawnFee = 0               -- charged on respawn, 0 = free (nothing is charged)
Config.FeeAccount = 'bank'          -- 'bank' | 'cash' (the other one is tried if the first is short)
Config.RespawnIfBroke = true        -- true: respawn is free when the player cannot pay; false: block until they can

-- Controls (GTA control ids): https://docs.fivem.net/docs/game-references/controls/
Config.Keys = {
    call = 38,                      -- E: hold to call a medic
    callLabel = 'E',
    respawn = 47,                   -- G: respawn once unlocked (the on-screen button works too)
    respawnLabel = 'G',
}
Config.CallHoldTime = 1500          -- ms the call key must be held
Config.CallCooldown = 30            -- seconds before the player can call again

-- Jobs counted as EMS. QBCore / Qbox count only on-duty players, ESX counts everyone with the job (ESX has no duty flag).
Config.EMSJobs = { 'ambulance', 'ems', 'doctor' }

-- Dispatch for the medic call: 'auto' | 'ps-dispatch' | 'cd_dispatch' | 'qs-dispatch' | 'none'
-- auto tries ps-dispatch, cd_dispatch, qs-dispatch (the first one that is started), else the built-in alert:
-- every on-duty EMS player gets a notification and a map blip at the patient's position.
Config.Dispatch = 'auto'
Config.FallbackBlipSeconds = 90     -- how long the built-in alert blip stays on the EMS player's map

-- Respawn points. The NEAREST one to where the player died is used. `name` is shown in the notification.
Config.Hospitals = {
    { name = 'Pillbox Hill Medical',  coords = vec4(298.6, -584.5, 43.3, 72.0) },
    { name = 'Mount Zonah Medical',   coords = vec4(-449.7, -340.8, 34.5, 80.0) },
    { name = 'Sandy Shores Medical',  coords = vec4(1839.6, 3672.9, 34.3, 210.0) },
    { name = 'Paleto Bay Medical',    coords = vec4(-247.8, 6331.4, 32.4, 45.0) },
}

Config.AccentColor = '#4fd1c5'      -- Cedar teal, used for the ring and the buttons
Config.BlurBackground = true        -- dim + blur the game behind the overlay
