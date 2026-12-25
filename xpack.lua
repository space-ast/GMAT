xpack("GMAT")
    set_homepage("https://gmat.atlassian.net/wiki/spaces/GW/")
    set_title("GMAT - General Mission Analysis Tool")
    set_description("GMAT is a software system for space mission design, navigation, and optimization.")
    set_copyright("Copyright (c) 2002-2026 United States Government as represented by the Administrator of the National Aeronautics and Space Administration. All Rights Reserved.")
    set_author("NASA GSFC, Thinking Systems, Inc. and GMAT contributors")
    set_licensefile("application/License.txt")
    set_license("Apache-2.0")
    set_version("R2026a")
    set_formats("zip")

    -- 二进制包只需要这些目标参与构建；插件目标在 on_load 中自动收集
    add_targets("gmat", "gmatconsole")

    -- 二进制包内容：GMAT 运行所需的目录结构
    add_installfiles("application/(**)")

    on_load(function(package)
        import("core.project.project")
        local version = package:version() or "dev"
        if package:with_binary() then
            package:set("basename", "GMAT-" .. version .. "-" .. package:plat() .. "-" .. package:arch())

            -- 通过 gmat.plugin 规则收集所有已启用的插件目标
            local plugin_targets = {}
            for targetname, target in pairs(project.targets()) do
                if target:is_enabled() and target:kind() == "shared" and target:rule("gmat.plugin") then
                    table.insert(plugin_targets, targetname)
                end
            end
            table.sort(plugin_targets)
            for _, targetname in ipairs(plugin_targets) do
                package:add("targets", targetname)
            end
        else
            package:set("basename", "GMAT-" .. version .. "-src")
        end
    end)

    -- 包内的 wxWidgets 等共享库本身没有 RUNPATH。去掉 --no-as-needed 后，
    -- libwx_gtk3u_core 对 libjpeg 等库的依赖需要由这些共享库自己从同目录找到。
    after_installcmd(function(package, batchcmds)
        if package:plat() ~= "linux" or not package:with_binary() then
            return
        end
        batchcmds:runv("sh", {"-c",
            "for f in \"$1\"/*.so*; do if [ -f \"$f\" ] && [ ! -L \"$f\" ]; then patchelf --set-rpath '$ORIGIN' \"$f\" || exit 1; fi; done; " ..
            "if patchelf --print-needed \"$2/GMAT\" | grep -qx 'libffi.so.6'; then patchelf --remove-needed libffi.so.6 \"$2/GMAT\" || exit 1; fi",
            "sh", package:libdir(), package:bindir()})
    end)
