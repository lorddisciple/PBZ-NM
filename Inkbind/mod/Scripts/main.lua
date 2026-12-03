-- Inkbind - key rebinding for Phantom Blade ZERO
-- Rebind every keyboard and mouse key, the ones the game's Controls menu locks included, from an in-game panel
-- (Insert or F8). Works with AZERTY keyboards (& é " ' ( - è _ ç à). Panel in English, French and Chinese.

local VERSION = "1.4.0"
local FRAME_MS = 16
local CHECK_S = 2.0

local function log(message)
    print("[Inkbind] " .. message .. "\n")
end

local K = require("keynames")
local B = require("bindings")
local panel_module = require("panel")
local updater_module = require("updater")

-- If UE4SS loads the script again, the older copy stops.
InkbindGeneration = (InkbindGeneration or 0) + 1
local GENERATION = InkbindGeneration
local function alive()
    return InkbindGeneration == GENERATION
end

B.start(log)
local MOD_DIR = ((debug.getinfo(1, "S").source or ""):match("^@?(.*[\\/])") or ""):gsub("[Ss]cripts[\\/]$", "")
local updater = updater_module.new({
    mod = "Inkbind",
    version = VERSION,
    dir = MOD_DIR,
    log = log,
    enabled = function() return B.settings().check_updates end,
})
local panel = panel_module.new(B, log, VERSION, updater)
B.panel_open = function() return panel.open end
log("Version " .. VERSION .. " loaded.")

-- One loop on the game thread: the panel every frame while it is open, the check every 2 seconds. os.clock gives
-- the real time passed, so animations stay smooth when the frame rate changes.
local last = os.clock()
local since_check = CHECK_S
local since_start = 0
local update_checked = false
local function frame()
    local now = os.clock()
    local dt = math.max(0.001, math.min(0.1, now - last))
    last = now
    pcall(panel.poll_pad_combo, dt)          -- L3 + R3 on the controller
    if panel.open then
        panel.tick(dt)
    end
    -- Updates: the automatic check waits 10 s after start, then the background job is watched every frame.
    since_start = since_start + dt
    if not update_checked and since_start > 10 then
        update_checked = true
        updater.check_if_due()
    end
    updater.poll()
    since_check = since_check + dt
    -- Every 2 s while the panel is open (it shows the keys), every 4 s in play: lighter on the game.
    if since_check >= (panel.open and CHECK_S or CHECK_S * 2) then
        since_check = 0
        B.sync()
        if panel.open then
            panel.redraw()
        end
    end
end

local problems = {}
local function guarded()
    local ok, problem = pcall(frame)
    if not ok and not problems[tostring(problem)] then
        problems[tostring(problem)] = true
        log("Loop problem: " .. tostring(problem))
    end
end

if LoopInGameThreadWithDelay then
    local handle
    handle = LoopInGameThreadWithDelay(FRAME_MS, function()
        if not alive() then
            if CancelDelayedAction and handle then
                pcall(CancelDelayedAction, handle)
            end
            return true
        end
        guarded()
        return false
    end)
else
    -- Older UE4SS builds: an async timer that hands the work to the game thread.
    local busy = false
    LoopAsync(FRAME_MS, function()
        if not alive() then
            return true
        end
        if not busy then
            busy = true
            ExecuteInGameThread(function()
                guarded()
                busy = false
            end)
        end
        return false
    end)
end

-- The keys that open the panel (read at start).
local function toggle()
    if not alive() then
        return
    end
    -- While the panel waits for a key, Insert / F8 can be chosen too: the panel reads them itself.
    if panel.capturing then
        return
    end
    local function run()
        local ok, problem = pcall(panel.toggle)
        if not ok then
            log("The panel could not be opened: " .. tostring(problem))
        end
    end
    if IsInGameThread and IsInGameThread() then
        run()
    else
        ExecuteInGameThread(run)
    end
end

local bound = {}
for _, key in ipairs(B.settings().open_keys) do
    local name = K.hotkey(key)
    if name and Key[name] and not bound[name] then
        bound[name] = true
        RegisterKeyBind(Key[name], toggle)
        bound[#bound + 1] = K.written(key)
    end
end
if #bound > 0 then
    log("Press " .. table.concat(bound, " or ") .. " in the game to open the panel.")
else
    log("No usable key to open the panel (open_key in settings.lua).")
end
