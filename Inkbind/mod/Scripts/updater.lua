-- Auto-updater for lorddisciple's mods (PBZ-NM on GitHub). The same file works in every mod.
--
-- How it works:
--   1. The repository publishes updates/<Mod>.txt: version, archive URL (a GitHub release), SHA-256, file list.
--   2. check() downloads that manifest (at most every 12 hours, or when the player asks) and compares versions.
--   3. install() runs only when the player asks: it downloads the archive, checks its SHA-256, unpacks it and
--      replaces the mod's files (never settings.lua). The new version runs at the next game start.
-- Lua in UE4SS has no network access, so the work is done by Windows' own tools (curl, certutil, tar), started in
-- the background from a small .cmd file; the mod watches for its result files every frame and never waits.
-- Only https://github.com/lorddisciple/PBZ-NM/releases/download/<Mod>-v... archives are accepted.

local U = {}

local REPO = "lorddisciple/PBZ-NM"
local CHECK_EVERY = 12 * 3600       -- seconds between automatic checks
local TIMEOUT = 180                 -- seconds before a background job is given up

local function read(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local text = file:read("*a")
    file:close()
    return text
end

local function write(path, text)
    local file = io.open(path, "wb")
    if not file then
        return false
    end
    file:write(text)
    file:close()
    return true
end

local function exists(path)
    local file = io.open(path, "rb")
    if file then
        file:close()
        return true
    end
    return false
end

-- "1.10.2" -> { 1, 10, 2 }. nil when it is not x.y.z.
local function parse_version(text)
    local a, b, c = tostring(text or ""):match("^(%d+)%.(%d+)%.(%d+)$")
    if not a then
        return nil
    end
    return { tonumber(a), tonumber(b), tonumber(c) }
end

function U.newer(candidate, current)
    local x, y = parse_version(candidate), parse_version(current)
    if not x or not y then
        return false
    end
    for i = 1, 3 do
        if x[i] ~= y[i] then
            return x[i] > y[i]
        end
    end
    return false
end

-- Reads and checks a manifest. Returns a table or nil and the reason.
function U.parse_manifest(text, mod)
    local m = {}
    for line in tostring(text or ""):gmatch("[^\r\n]+") do
        local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key then
            m[key] = value
        end
    end
    if m.mod ~= mod then
        return nil, "manifest is for another mod"
    end
    if not parse_version(m.version) then
        return nil, "bad version"
    end
    local prefix = "https://github.com/" .. REPO .. "/releases/download/" .. mod .. "-v" .. m.version .. "/"
    if type(m.url) ~= "string" or m.url:sub(1, #prefix) ~= prefix or not m.url:match("^[%w%-%._~:/]+%.zip$") then
        return nil, "archive URL not allowed"
    end
    m.sha256 = (m.sha256 or ""):lower()
    if not m.sha256:match("^%x+$") or #m.sha256 ~= 64 then
        return nil, "bad sha256"
    end
    m.list = {}
    for path in (m.files or ""):gmatch("[^,]+") do
        if not path:match("^[%w_%-%./]+$") or path:find("..", 1, true) or path:sub(1, 1) == "/" then
            return nil, "bad file name in manifest"
        end
        if path ~= "Scripts/settings.lua" then
            m.list[#m.list + 1] = path
        end
    end
    if #m.list == 0 then
        return nil, "empty file list"
    end
    return m
end

-- opts: mod, version, dir (the mod folder, ending with a slash), log(text), enabled() -> bool
function U.new(opts)
    local self = {
        state = "idle",         -- idle, checking, current, available, installing, installed, failed
        latest = nil,           -- manifest of the newer version, when there is one
        problem = nil,
    }
    local dir = opts.dir:gsub("/", "\\")
    if dir:sub(-1) ~= "\\" then
        dir = dir .. "\\"
    end
    local work = dir .. "update\\"
    local job, started = nil, 0
    local manual = false

    local function log(text)
        opts.log(text)
    end

    local function can_run()
        return type(os.execute) == "function"
    end

    local function ensure_work_dir()
        if exists(work .. "keep") then
            return true
        end
        os.execute('mkdir "' .. work:sub(1, -2) .. '" 2>nul')
        return write(work .. "keep", opts.mod .. " updater work folder. Safe to delete.\n")
    end

    -- Writes a .cmd made of `lines` (paths relative to the work folder via %~dp0) and starts it in the background.
    local function run(name, lines)
        local script = work .. name .. ".cmd"
        local body = "@echo off\r\ncd /d \"%~dp0\"\r\n" .. table.concat(lines, "\r\n") .. "\r\n:end\r\necho done> " ..
            name .. ".done\r\nexit /b 0\r\n"
        os.remove(work .. name .. ".done")
        if not write(script, body) then
            return false
        end
        -- "cmd /d /c call": the window closes by itself when the job ends (start on a .cmd file would use cmd /K
        -- and leave a prompt open). /min keeps it minimised; <nul so nothing ever waits for the keyboard.
        os.execute('start "" /min cmd /d /c call "' .. script .. '" <nul')
        job, started = name, os.time()
        return true
    end

    local function fail(reason)
        self.state, self.problem, job = "failed", reason, nil
        log("Update: " .. reason)
    end

    function self.check(asked)
        if self.state == "checking" or self.state == "installing" then
            return
        end
        if not can_run() then
            return fail("this UE4SS build can't start programs, updates are off.")
        end
        if not ensure_work_dir() then
            return fail("can't write in " .. work)
        end
        manual = asked == true
        local url = "https://raw.githubusercontent.com/" .. REPO .. "/main/updates/" .. opts.mod .. ".txt"
        write(work .. "last_check.txt", tostring(os.time()))
        self.state, self.problem = "checking", nil
        run("check", {
            "del /q manifest.txt manifest.part 2>nul",
            'curl.exe -s -f -L --max-time 30 -o manifest.part "' .. url .. '" <nul || goto end',
            "move /y manifest.part manifest.txt >nul",
        })
    end

    -- Automatic check at start, at most every CHECK_EVERY seconds.
    function self.check_if_due()
        if not opts.enabled() then
            return
        end
        local last = tonumber(read(work .. "last_check.txt") or "") or 0
        if os.time() - last >= CHECK_EVERY then
            self.check(false)
        end
    end

    function self.install()
        if self.state ~= "available" or not self.latest then
            return
        end
        self.state = "installing"
        run("install", {
            "del /q package.zip package.part hash.txt 2>nul",
            "if exist staging rmdir /s /q staging",
            'curl.exe -s -f -L --max-time 300 -o package.part "' .. self.latest.url .. '" <nul || goto end',
            "move /y package.part package.zip >nul",
            "certutil -hashfile package.zip SHA256 > hash.txt <nul",
            "mkdir staging",
            "tar -xf package.zip -C staging <nul",
        })
    end

    local function finish_check()
        local text = read(work .. "manifest.txt")
        if not text then
            return fail("could not reach GitHub.")
        end
        local m, reason = U.parse_manifest(text, opts.mod)
        if not m then
            return fail(reason)
        end
        if U.newer(m.version, opts.version) then
            self.state, self.latest = "available", m
            log("Update available: " .. opts.mod .. " " .. m.version .. " (you have " .. opts.version ..
                "). Open the panel and press U to install it.")
        else
            self.state = "current"
            if manual then
                log("Up to date (" .. opts.version .. ").")
            end
        end
    end

    -- Copies the unpacked files over the mod: all to .new first, then swapped in, so a failure leaves the old files.
    local function finish_install()
        local m = self.latest
        if not exists(work .. "package.zip") then
            return fail("could not download the update from GitHub. Nothing was changed.")
        end
        local hash = (read(work .. "hash.txt") or ""):lower():gsub("%s", "")
        if not hash:find(m.sha256, 1, true) then
            return fail("the download is damaged or not the published file (SHA-256 mismatch). Nothing was changed.")
        end
        local from = work .. "staging\\platform\\steam\\ue4ss\\Mods\\" .. opts.mod .. "\\"
        local staged = {}
        for _, path in ipairs(m.list) do
            local native = path:gsub("/", "\\")
            local data = read(from .. native)
            if not data then
                return fail("the archive is missing " .. path .. ". Nothing was changed.")
            end
            if path:find("/", 1, true) then
                os.execute('mkdir "' .. (dir .. native):match("^(.*)\\[^\\]+$") .. '" 2>nul')
            end
            if not write(dir .. native .. ".new", data) then
                return fail("can't write " .. path .. ". Nothing was changed.")
            end
            staged[#staged + 1] = dir .. native
        end
        for _, target in ipairs(staged) do
            os.remove(target)
            os.rename(target .. ".new", target)
        end
        self.state = "installed"
        log("Updated to " .. m.version .. ". Restart the game to use it.")
    end

    -- Called every frame by main.lua: looks for the result of the background job.
    function self.poll()
        if not job then
            return
        end
        if exists(work .. job .. ".done") then
            local finished = job
            job = nil
            if finished == "check" then
                finish_check()
            else
                finish_install()
            end
        elseif os.time() - started > TIMEOUT then
            fail("no answer from GitHub, try again later.")
        end
    end

    return self
end

return U
