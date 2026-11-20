-- Project Zomboid Vitality Project: passing out (health overhaul). Used by
-- shock (DanTraits_Blood.lua), concussion (DanTraits_Concussion.lua) and
-- Fear of Blood.
--
-- Passing out: the fall, then sitting on the floor, the screen faded to
-- black, movement, attacks and shoves blocked, until the time is up; then
-- the screen comes back and "You come round". The time is game minutes
-- (so it follows the day length and stops while paused), but never under
-- FT_MIN_REAL_S real seconds, so a short faint is felt.
--
-- Tried in play (2026-09-28):
--   the fall: the game's shove-fall (setBumpType "stagger" and the BumpFall
--     variables, as its debug stagger does) drops the character.
--   holding them down with setBlockMovement alone does not: they get
--     straight back up from the fall.
--   sleep does take control away, but in single player, while every player
--     is asleep, time runs at a flat 200x (GameTime.getUnmoddedMultiplier),
--     and the character stays standing.
--   the sit-on-the-ground state (EventSitOnGround, which only a movement key
--     normally ends) holds, with movement blocked, in real time. Chosen.
--   the knocked-down state (setKnockedDown) ended up the same, sitting.
--
-- In a vehicle there is no fall and no sitting on the floor (the seat holds
-- you); the screen goes black and the controls are dead just the same, and
-- a driver's engine cuts out, so the car rolls to a stop instead of driving
-- on. Not yet tried in play.
--
-- A faint is shallow: a new wound (a bite, a scratch, a cut: a zombie
-- getting to you) brings you round at once. A knockout (concussion) is not:
-- you stay down whatever happens.
--
--   DanTraits_PassOut(player, minutes, textKey, deep)   pass out for game minutes;
--                                                  deep: an attack doesn't wake you
--   DanTraits_Collapse(player)                    just the fall
--   DanTraits_IsPassedOut(player)
-- Hook offered: passingOut (nil, player), at every fall and every pass-out,
-- before anything else happens (SpiffBoy puts the console away).
-- Console: faint fall | faint out [game minutes]
require "DanTraits"

local notify = DanTraits_Notify

local FT_MIN_REAL_S   = 8       -- never out for less than this, in real seconds
local FT_SETTLE_MS    = 1500    -- let the fall play out before sitting down
local FT_FALL_WOUND_MS = 4000   -- a scratch from the fall itself does not wake you (found in game: every diabetic blackout ended at once)
-- Time while you are out. The speed buttons and keys are the player's the
-- whole time. Once the real-seconds floor has passed the mod presses the
-- faster fast-forward for them, once, if the game is still at normal speed
-- (a fifteen-minute heart attack had to be sat through, 2026-10-09); after
-- that it leaves the speed alone, so play, either fast-forward or pause
-- sticks, and the game's own drop to normal speed when a zombie is close
-- holds. Coming round puts a fast speed back to normal. Single player only.
--
-- Read from the jar 2026-11-12 (SpeedControls.SetCurrentGameSpeed):
-- setGameSpeed only says which button is lit, and puts the real multiplier
-- (GameTime.multiplier) back to 1. The buttons and the keys set the
-- multiplier themselves afterwards (5, 20, 40: SpeedControlsHandler.lua). The
-- code here used to call setGameSpeed(3) alone, on every frame the speed was
-- under 3: time never ran fast, no button was lit, and a click on the first
-- fast-forward was undone a frame later. That was the locked time controls.
local FT_FAST_SPEED   = 3       -- the speed controls' third step (the faster fast-forward)
local FT_FAST_MULT    = 20      -- and the multiplier that step runs at

local function gameSpeed()
    local speed = nil
    if getGameSpeed then pcall(function() speed = getGameSpeed() end) end
    return speed
end

-- the step and its multiplier, in the order the game's own keys set them
local function setSpeed(speed, mult)
    if not setGameSpeed then return end
    pcall(setGameSpeed, speed)
    pcall(function() getGameTime():setMultiplier(mult) end)
end

local function singlePlayer()
    return not (isClient and isClient())
end

function DanTraits_Collapse(player)
    if not player or player:isDead() then return false end
    DanTraits_RunHooks("passingOut", nil, player)
    local front = true
    if ZombRand then front = ZombRand(2) == 0 end
    return pcall(function()
        player:setBumpType("stagger")
        player:setVariable("BumpDone", false)
        player:setVariable("BumpFall", true)
        player:setVariable("BumpFallType", front and "pushedFront" or "pushedBehind")
    end)
end

-- the one who is out: { player, startMs, untilMs, untilHours, textKey, deep, wounds, ticks, sped }
local hold = nil
local FT_CHECK_TICKS = 10      -- look for new wounds this often

-- open wounds, counted: a new one means something got to you
local function woundCount(player)
    local n = 0
    DanTraits_EachPart(player, function(part)
        for _, wound in ipairs({ "getScratchTime", "getCutTime", "getBiteTime", "getDeepWoundTime" }) do
            if DanTraits_PartNum(part, wound) > 0 then n = n + 1 end
        end
    end, "Faint")
    return n
end

local worldHours = DanTraits_WorldHours

local function setBlocked(player, blocked)
    pcall(function() player:setBlockMovement(blocked) end)
    pcall(function() player:setIgnoreMovement(blocked) end)
    pcall(function() player:setAuthorizeMeleeAction(not blocked) end)
    pcall(function() player:setAuthorizeShoveStomp(not blocked) end)
end

-- The game draws its fade after the UI unless told otherwise, so a faded
-- screen hid the pause menu too (Escape did nothing you could see). Vanilla
-- sleep sets the fade to draw before the UI, so the menu, the inventory and
-- the moodles stay on top of the black; the same here.
local function fade(player, out)
    pcall(function()
        local num = player:getPlayerNum()
        if out then
            pcall(UIManager.setFadeBeforeUI, num, true)
            UIManager.FadeOut(num, 1)
        else
            UIManager.FadeIn(num, 1)
        end
    end)
end

local function vehicleOf(player)
    local v = nil
    pcall(function() v = player:getVehicle() end)
    return v
end

local function sittingDown(player)
    local sitting = false
    pcall(function() sitting = player:isSitOnGround() end)
    return sitting
end

local function sitDown(player)
    if player:isDead() or vehicleOf(player) or sittingDown(player) then return end
    pcall(function() player:reportEvent("EventSitOnGround") end)
end

-- you come round where you fell: on the floor, and you get up yourself (a
-- movement key, as from any sit). Found in play 2026-10-09: after a heart
-- attack the character came round standing. Sat down again now and a few
-- frames on, in case letting go of the movement block stood them up.
local function comeRound(say)
    if not hold then return end
    local player, key = hold.player, hold.textKey
    setBlocked(player, false)
    fade(player, false)
    if singlePlayer() and (gameSpeed() or 0) > 1 then setSpeed(1, 1) end   -- whoever set it fast
    hold = nil
    if player:isDead() then return end
    sitDown(player)
    if DanTraits_Later then
        DanTraits_Later(2, function() sitDown(player) end, "faint:sit")
        DanTraits_Later(10, function() sitDown(player) end, "faint:sit")
    end
    if say then notify(player, key) end
end

function DanTraits_IsPassedOut(player)
    return hold ~= nil and hold.player == player
end

-- the driver goes out: cut the engine. The direct call, as vanilla's own
-- ISShutOffVehicleEngine does; B42 has no "shutOff" client command (the
-- sendClientCommand line in its ISExitVehicle is commented out), so sending
-- one succeeds and does nothing.
local function stopCar(player, car)
    local driving = false
    pcall(function() driving = car:getDriver() == player end)
    if not driving then return end
    pcall(function() car:shutOff() end)
end

function DanTraits_PassOut(player, minutes, textKey, deep)
    if not player or player:isDead() or hold then return false end
    DanTraits_RunHooks("passingOut", nil, player)
    local car = vehicleOf(player)
    if car then stopCar(player, car) else DanTraits_Collapse(player) end
    minutes = tonumber(DanTraits_RunHooks("passOutMinutes", minutes or 5, player, deep)) or minutes or 5   -- Thick Skull
    local now = getTimestampMs()
    hold = { player = player, startMs = now, untilMs = now + FT_MIN_REAL_S * 1000,
             untilHours = worldHours() + (minutes or 5) / 60, textKey = textKey or "UI_DanTraits_ComeTo",
             deep = deep == true, wounds = woundCount(player), ticks = 0 }
    setBlocked(player, true)
    fade(player, true)
    return true
end

local function onFaintTick()
    if not hold then return end
    local player = hold.player
    if player:isDead() then comeRound(false) return end
    local now = getTimestampMs()
    if now >= hold.untilMs and worldHours() >= hold.untilHours then
        comeRound(true)
        return
    end
    hold.ticks = hold.ticks + 1
    if not hold.sped and now >= hold.untilMs and singlePlayer() then
        local speed = gameSpeed()
        if speed and speed > 0 then          -- 0 is paused: wait for the game to run again
            hold.sped = true                 -- once; from here the speed is the player's
            if speed == 1 then setSpeed(FT_FAST_SPEED, FT_FAST_MULT) end   -- a speed already picked stays
        end
    end
    if not hold.deep and hold.ticks % FT_CHECK_TICKS == 0 then
        local n = woundCount(player)
        if now - hold.startMs < FT_FALL_WOUND_MS then
            n = math.max(n, hold.wounds)   -- still landing: what the fall did counts as already there
        elseif n > hold.wounds then
            hold.textKey = "UI_DanTraits_JoltedAwake"
            comeRound(true)
            return
        end
        hold.wounds = n
    end
    setBlocked(player, true)
    if vehicleOf(player) then return end   -- the seat holds you
    if now - hold.startMs >= FT_SETTLE_MS then sitDown(player) end
end
DanTraits_FaintTick = onFaintTick

DanTraits_ExtraCommands = DanTraits_ExtraCommands or {}
DanTraits_ExtraCommands.faint = function(player, args)
    if args[1] == "fall" then return "collapsed: " .. tostring(DanTraits_Collapse(player)) end
    if args[1] == "out" then
        local minutes = tonumber(args[2]) or 5
        return "out for " .. tostring(minutes) .. " game minutes: " .. tostring(DanTraits_PassOut(player, minutes))
    end
    return "faint fall | faint out [game minutes]"
end

Events.OnTick.Add(onFaintTick)
