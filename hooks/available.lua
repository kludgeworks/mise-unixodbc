-- hooks/available.lua
-- Returns a list of available versions for the tool
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#available-hook

function PLUGIN:Available(ctx)
    local http = require("http")

    -- unixODBC publishes versions on their download page
    local download_url = "https://www.unixodbc.org/download.html"

    local resp, err = http.get({
        url = download_url,
    })

    if err ~= nil then
        error("Failed to fetch versions: " .. err)
    end
    if resp.status_code ~= 200 then
        error("unixODBC download page returned status " .. resp.status_code .. ": " .. resp.body)
    end

    local result = {}
    local html_content = resp.body

    -- Parse HTML to find version links using the pattern from Homebrew livecheck
    -- Pattern: href=.*?unixODBC[._-]v?(\d+(?:\.\d+)+)\.t
    for version in html_content:gmatch("unixODBC%-(%d+%.%d+%.%d+)%.tar%.gz") do
        -- Check if we've already added this version
        local found = false
        for _, existing in ipairs(result) do
            if existing.version == version then
                found = true
                break
            end
        end

        if not found then
            local note = nil
            -- Mark the latest version (2.3.14 as of now)
            if version == "2.3.14" then
                note = "latest"
            end

            table.insert(result, {
                version = version,
                note = note,
            })
        end
    end

    -- If no versions found via parsing, provide the known current version
    if #result == 0 then
        table.insert(result, {
            version = "2.3.14",
            note = "latest",
        })
    end

    -- Sort versions in descending order (newest first)
    table.sort(result, function(a, b)
        local function version_to_number(v)
            local major, minor, patch = v:match("(%d+)%.(%d+)%.(%d+)")
            return (tonumber(major) or 0) * 10000 + (tonumber(minor) or 0) * 100 + (tonumber(patch) or 0)
        end
        return version_to_number(a.version) > version_to_number(b.version)
    end)

    return result
end
