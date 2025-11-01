-- hooks/post_install.lua
-- Performs additional setup after installation
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#postinstall-hook

function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    local path = sdkInfo.path
    local version = sdkInfo.version

    -- unixODBC requires building from source using autotools
    -- Use temporary prefix to avoid source/destination conflicts during make install
    local temp_prefix = "/tmp/unixodbc-install-" .. version .. "-" .. os.time()

    print("Building unixODBC " .. version .. "...")

    -- Build unixODBC using the same approach as Homebrew
    local build_cmd = string.format(
        "cd %s && ./configure --disable-debug --disable-dependency-tracking --prefix=%s --enable-gui=no && make && make install",
        path,
        temp_prefix
    )

    local build_result = os.execute(build_cmd)
    if build_result ~= 0 then
        error("Build failed for unixODBC " .. version)
    end

    -- Move built files to final installation location
    print("Installing unixODBC " .. version .. "...")
    local copy_result = os.execute("cp -r " .. temp_prefix .. "/* " .. path .. "/")
    if copy_result ~= 0 then
        error("Failed to copy built files to installation directory")
    end

    -- Clean up temporary installation
    os.execute("rm -rf " .. temp_prefix)

    -- Verify installation works (same test as Homebrew)
    local verify_result = os.execute(path .. "/bin/odbcinst -j > /dev/null 2>&1")
    if verify_result ~= 0 then
        error("unixODBC installation verification failed")
    end

    print("unixODBC " .. version .. " installed successfully!")
end
