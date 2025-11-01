function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    local path = sdkInfo.path
    local version = sdkInfo.version

    print("Building unixODBC " .. version .. "...")
    print("Installation directory: " .. path)

    local handle = io.popen("nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4")
    local ncpu = handle and handle:read("*a") or ""
    if handle then
        handle:close()
    end
    ncpu = (ncpu:gsub("%s+", ""))
    if ncpu == "" then
        ncpu = "4"
    end
    print("Using " .. ncpu .. " parallel jobs for compilation")

    local configure_cmd = string.format(
        "cd %q && ./configure --disable-debug --disable-dependency-tracking --prefix=%q --enable-gui=no --enable-static",
        path,
        path
    )
    local result = os.execute(configure_cmd)
    if result ~= 0 then
        error(
            "Configuration failed for unixODBC "
                .. version
                .. ". Check that build dependencies (gcc, make) are installed."
        )
    end

    local make_cmd = string.format("cd %q && make -j%s", path, ncpu)
    result = os.execute(make_cmd)
    if result ~= 0 then
        error("Compilation failed for unixODBC " .. version)
    end

    -- Use DESTDIR to avoid installing over source files
    local staging_dir = path .. "/staging"
    local install_cmd = string.format("cd %q && make install DESTDIR=%q", path, staging_dir)
    result = os.execute(install_cmd)
    if result ~= 0 then
        error("Installation failed for unixODBC " .. version)
    end

    -- Copy from staging to final location
    local copy_cmd = string.format("cd %q && cp -r %q/* . && rm -rf %q", path, staging_dir .. path, staging_dir)
    result = os.execute(copy_cmd)
    if result ~= 0 then
        error("Failed to copy installed files to final location for unixODBC " .. version)
    end

    local verify_cmd = string.format("%q/bin/odbcinst -j > /dev/null 2>&1", path)
    local verify_result = os.execute(verify_cmd)
    if verify_result ~= 0 then
        error("Installation verification failed. odbcinst is not working correctly.")
    end

    print("✓ unixODBC " .. version .. " installed successfully!")
end