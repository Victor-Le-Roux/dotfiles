local settings = require("modules.settings")
local scripts = settings.paths.scripts

local function shell_quote(value)
    return "'" .. string.gsub(value, "'", "'\\''") .. "'"
end

local function run_if_available(binary, command, rules)
    hl.exec_cmd(
        "if command -v "
            .. shell_quote(binary)
            .. " >/dev/null 2>&1; then exec "
            .. command
            .. "; fi",
        rules
    )
end

local function start_once(binary, command)
    hl.exec_cmd(
        "if command -v "
            .. shell_quote(binary)
            .. " >/dev/null 2>&1 && ! pgrep -x "
            .. shell_quote(binary)
            .. " >/dev/null 2>&1; then exec "
            .. command
            .. "; fi"
    )
end

local function restore_aoc_transform()
    local command = scripts .. "/restore_aoc_transform.sh"
    hl.exec_cmd(
        "if [ -x " .. shell_quote(command) .. " ]; then exec " .. shell_quote(command) .. "; fi"
    )
end

local function start_session()
    run_if_available(
        "dbus-update-activation-environment",
        "sh -c 'dbus-update-activation-environment --systemd HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
            .. " && systemctl --user start wayvnc-tailscale.service'"
    )
    start_once("waybar", "waybar")
    start_once("mako", "mako")
    start_once("kdeconnectd", "kdeconnectd")
    start_once("awww-daemon", "awww-daemon")
    hl.exec_cmd(
        "if command -v awww >/dev/null 2>&1; then "
            .. "for i in $(seq 1 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done; "
            .. "awww query >/dev/null 2>&1 && exec "
            .. shell_quote(scripts .. "/apply_estampe_wallpaper.sh")
            .. "; fi"
    )
    restore_aoc_transform()
end

hl.on("hyprland.start", start_session)

hl.on("monitor.added", function(monitor)
    if monitor == nil then
        return
    end

    local description = string.lower(monitor.description or "")
    if monitor.name == settings.monitors.secondary.output or string.find(description, "aoc", 1, true) then
        restore_aoc_transform()
    end
end)
