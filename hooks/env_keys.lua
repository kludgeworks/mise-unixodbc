-- hooks/env_keys.lua
-- Configures environment variables for the installed tool
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#envkeys-hook

function PLUGIN:EnvKeys(ctx)
    -- Available context:
    -- ctx.path - Main installation path
    -- ctx.runtimeVersion - Full version string
    -- ctx.sdkInfo[PLUGIN.name] - SDK information

    local mainPath = ctx.path

    -- unixODBC requires comprehensive environment setup for ODBC functionality
    local env_vars = {
        -- unixODBC home directory
        {
            key = "UNIXODBC_HOME",
            value = mainPath,
        },
        -- Add binaries to PATH (odbcinst, isql, etc.)
        {
            key = "PATH",
            value = mainPath .. "/bin",
        },
        -- PKG_CONFIG_PATH for development libraries
        {
            key = "PKG_CONFIG_PATH",
            value = mainPath .. "/lib/pkgconfig",
        },
    }

    -- RUNTIME object is provided by mise/vfox
    -- Add platform-specific library paths
    if RUNTIME.osType == "Darwin" then
        -- macOS uses DYLD_LIBRARY_PATH
        table.insert(env_vars, {
            key = "DYLD_LIBRARY_PATH",
            value = mainPath .. "/lib",
        })
    elseif RUNTIME.osType == "Linux" then
        -- Linux uses LD_LIBRARY_PATH
        table.insert(env_vars, {
            key = "LD_LIBRARY_PATH",
            value = mainPath .. "/lib",
        })
    end
    -- Windows doesn't typically use these library path variables for ODBC

    return env_vars
end
