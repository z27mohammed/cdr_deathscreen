-- Client framework bridge: Qbox (qbx_core), QBCore (qb-core), ESX (es_extended). Detected at start.
Bridge = {}

local framework = 'none'
local QBCore, ESX

local function started(name)
    return GetResourceState(name) == 'started'
end

if started('qbx_core') then
    framework = 'qbx'
elseif started('qb-core') then
    framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
elseif started('es_extended') then
    framework = 'esx'
    ESX = exports.es_extended:getSharedObject()
end

Bridge.framework = framework

---@return boolean
function Bridge.IsLoaded()
    if framework == 'qbx' or framework == 'qb' then
        return LocalPlayer.state.isLoggedIn == true
    elseif framework == 'esx' then
        return ESX.IsPlayerLoaded()
    end
    return true
end

---@param ignoreFramework boolean? only trust the ped (used right after a respawn, while the framework flag is still stale)
---@return boolean
function Bridge.IsDead(ignoreFramework)
    if not ignoreFramework then
        if framework == 'qbx' or framework == 'qb' then
            local pd = framework == 'qbx' and exports.qbx_core:GetPlayerData() or QBCore.Functions.GetPlayerData()
            local m = pd and pd.metadata
            if m and (m.isdead or m.inlaststand) then return true end
        elseif framework == 'esx' then
            if LocalPlayer.state.dead == true or LocalPlayer.state.isDead == true then return true end
        end
    end
    return IsEntityDead(cache.ped)
end
