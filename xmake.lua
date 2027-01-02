set_xmakever("3.0.0")

set_project("Arcane-Disenchanter-NG")
set_version("1.1.1")
set_license("GPL-3.0")
set_languages("c++23")
set_optimize("faster")
set_warnings("allextra", "error")

set_allowedarchs("windows|x64")
set_allowedmodes("debug", "releasedbg")

set_defaultarchs("windows|x64")
set_defaultmode("releasedbg")

add_rules("mode.debug", "mode.releasedbg")
add_rules("plugin.vsxmake.autoupdate")

set_policy("package.requires_lock", true)

-- configure local CommonLibSSE-NG before including it
-- set_config("skyrim_vr", false)
-- set_config("skse_xbyak", true)
-- includes("lib/commonlibsse-ng")
set_config("skyrim_vr", true)
set_config("skse_xbyak", true)
includes("lib/commonlibsse-ng")

-- require only remaining external packages
add_requires("toml++")

target("Arcane-Disenchanter-NG")
    add_deps("commonlibsse-ng")
    add_packages("toml++")

    add_rules("commonlibsse-ng.plugin", {
        name = "Arcane-Disenchanter-NG",
        author = "digital-apple"
    })

    add_files("source/**.cpp")
    add_headerfiles("include/**.h", "include/**.hpp")
    add_includedirs("include")
    set_pcxxheader("include/PCH.h")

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
