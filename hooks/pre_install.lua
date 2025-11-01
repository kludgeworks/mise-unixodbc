-- hooks/pre_install.lua
-- Returns download information for a specific version
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#preinstall-hook

function PLUGIN:PreInstall(ctx)
    local version = ctx.version

    -- unixODBC distributes source tarballs only
    local url = "https://www.unixodbc.org/unixODBC-" .. version .. ".tar.gz"
    local mirror_url = "https://fossies.org/linux/privat/unixODBC-" .. version .. ".tar.gz"

    -- Known SHA256 checksums for common versions (from Homebrew)
    local checksums = {
        ["2.3.14"] = "4e2814de3e01fc30b0b9f75e83bb5aba91ab0384ee951286504bb70205524771",
    }

    local sha256 = checksums[version]

    return {
        version = version,
        url = url,
        sha256 = sha256, -- Optional but recommended for security
        note = "Downloading unixODBC " .. version .. " source",
        -- Provide mirror as fallback
        addition = {
            {
                name = "mirror",
                url = mirror_url,
                sha256 = sha256,
            },
        },
    }
end
