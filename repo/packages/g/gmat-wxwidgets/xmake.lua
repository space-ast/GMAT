-- 带 GL/STC 组件链接的 wxwidgets 包
-- 继承官方 wxwidgets 包配置，只在官方安装逻辑之上补齐 Linux 下遗漏的组件库

package("gmat-wxwidgets")
    set_base("wxwidgets")
    -- 继承的官方 Linux 补丁按子包目录解析，需在本包中保留同名补丁文件

    on_load(function (package)
        package:base():script("load")(package)
        -- 基础包的 on_load 会向子包写入 defines、deps，遮蔽基础包顶层声明的同名字段，这里补回
        package:add("defines", package:base():get("defines") or {})
        package:add("deps", package:base():get("deps") or {})

        if package:is_plat("linux") then
            -- 上游为修复 X11 测试链接注入了 -Wl,--no-as-needed，它会把所有传递依赖
            -- 强行写入消费者的 NEEDED（例如通过 glib 引入的 libffi）。
            -- 改为正常的 --as-needed，并显式链接 wxWidgets 实际需要的 X11 库。
            local function set_as_needed(pkg)
                local ldflags = {}
                for _, flag in ipairs(table.wrap(pkg:get("ldflags"))) do
                    if flag ~= "-Wl,--no-as-needed" then
                        table.insert(ldflags, flag)
                    end
                end
                local found
                for _, flag in ipairs(ldflags) do
                    if flag == "-Wl,--as-needed" then
                        found = true
                    end
                end
                if not found then
                    table.insert(ldflags, "-Wl,--as-needed")
                end
                pkg:set("ldflags", ldflags)
                print("[GMAT] %s ldflags: %s", pkg:name(), table.concat(ldflags, " "))
            end
            set_as_needed(package)
            if package:base() then
                set_as_needed(package:base())
            end
            package:add("links", "X11", "Xext", "Xtst", "xkbcommon")

            -- links 同样会被遮蔽，先继承基础包顶层的 pango 等链接，再补官方缺失的 gl、stc 组件
            package:add("links", package:base():get("links") or {})

            local version = package:version()
            local suffix = version:major() .. "." .. version:minor()
            -- 官方包没有链接 gl、stc 组件，GMAT 的绘图画布和脚本编辑器分别需要
            -- wxGLCanvas（wx_gtk3u_gl）和 wxStyledTextCtrl（wx_gtk3u_stc）
            package:add("links", "wx_gtk3u_gl-" .. suffix, "wx_gtk3u_stc-" .. suffix)
        end
    end)
