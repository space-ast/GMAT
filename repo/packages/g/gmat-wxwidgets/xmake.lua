-- 带 GL/STC 组件链接的 wxwidgets 包
-- 继承官方 wxwidgets 包配置，只在官方安装逻辑之上补齐 Linux 下遗漏的组件库

package("gmat-wxwidgets")
    set_base("wxwidgets")
    -- 继承的官方 Linux 补丁按子包目录解析，需在本包中保留同名补丁文件

    on_install(function (package)
        -- 先执行官方安装逻辑；Linux 下它会给子包追加 xrc/html/qa/core/xml/net/base 等链接
        package:base():script("install")(package)

        if package:is_plat("linux") then
            -- 子包声明 links 后不会再回退读取基础包顶层声明的 pango 等链接，这里显式继承
            package:add("links", package:base():get("links") or {})

            local version = package:version()
            local suffix = version:major() .. "." .. version:minor()
            -- 官方包没有链接 gl、stc 组件，GMAT 的绘图画布和脚本编辑器分别需要
            -- wxGLCanvas（wx_gtk3u_gl）和 wxStyledTextCtrl（wx_gtk3u_stc）
            package:add("links", "wx_gtk3u_gl-" .. suffix, "wx_gtk3u_stc-" .. suffix)
        end
    end)
