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

    -- Linux 发布包继续依赖系统 GTK/GL/X11，只额外携带 wxWidgets 实际链接的 libjpeg，
    -- 不关闭 install.strip_packagelibs，避免把整套系统 GUI 库打进包里。
    after_installcmd(function(package, batchcmds)
        if package:plat() ~= "linux" or not package:with_binary() then
            return
        end
        local project = import("core.project.project")
        local wxwidgets = project.required_package("wxwidgets")
        local libjpeg
        if wxwidgets then
            for _, libfile in ipairs(table.wrap(wxwidgets:get("libfiles"))) do
                if path.filename(libfile) == "libjpeg.so" then
                    libjpeg = libfile
                    break
                end
            end
        end
        if not libjpeg then
            raise("libjpeg.so was not found in the wxwidgets package libraries")
        end
        batchcmds:mkdir(package:libdir())
        batchcmds:cp(libjpeg, path.join(package:libdir(), "libjpeg.so"))
        print("[GMAT] bundled wxWidgets libjpeg: %s", libjpeg)
    end)
