-- set minimum xmake version
set_xmakever("3.0.0")

-- configure CommonLibSSE-NG options before including it
set_config("skyrim_vr", false)
set_config("skse_xbyak", true)
includes("lib/commonlibsse-ng")

-- require only your remaining external packages
add_requires("toml++")

-- set project
set_project("Arcane-Disenchanter-NG")
set_version("1.1.0")
set_license("MIT")
set_languages("c++23")
set_optimize("faster")
set_warnings("allextra", "error")

-- set allowed
set_allowedarchs("windows|x64")
set_allowedmodes("debug", "releasedbg")

-- set defaults
set_defaultarchs("windows|x64")
set_defaultmode("releasedbg")

-- add rules
add_rules("mode.debug", "mode.releasedbg")
add_rules("plugin.vsxmake.autoupdate")

-- set policies
set_policy("package.requires_lock", true)

-- require packages
add_requires("toml++", "xbyak", "commonlibsse-ng", { configs = { skse_xbyak = true, skyrim_vr = false } })

-- targets
target("Arcane-Disenchanter-NG")
    add_deps("commonlibsse-ng")
    add_packages("toml++")

    -- note: rule name no longer has '@' prefix when included locally
    add_rules("commonlibsse-ng.plugin", {
        name = "Arcane-Disenchanter-NG",
        author = "digital-apple"
    })

    -- add src files
    add_files("source/**.cpp")
    add_headerfiles("include/**.h", "include/**.hpp")
    add_includedirs("include")
    set_pcxxheader("include/PCH.h")

    -- copy build files to MODS or SKYRIM paths
    after_build(function(target)
        local copy = function(env, ext)
            for _, env in pairs(env:split(";")) do
                if os.exists(env) then
                    local plugins = path.join(env, ext, "SKSE/Plugins")
                    os.mkdir(plugins)
                    os.trycp(target:targetfile(), plugins)
                    os.trycp(target:symbolfile(), plugins)
                end
            end
        end
        if os.getenv("SKYRIM_MODS_PATH") then
            copy(os.getenv("SKYRIM_MODS_PATH"), target:name())
        elseif os.getenv("SKYRIM_PATH") then
            copy(os.getenv("SKYRIM_PATH"), "Data")
        end
    end)
