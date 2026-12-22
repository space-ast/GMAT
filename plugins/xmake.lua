rule("gmat.plugin")
    on_config(function(target)
        if target:is_plat("windows") then
            target:set("basename", "lib" .. target:name())
        elseif target:is_plat("linux") then
            target:add("rpathdirs", "$ORIGIN/../lib")
        end
    end)
    -- 插件独立安装：只复制插件自身，不递归复制共享依赖
    on_installcmd(function(target, batchcmds, opt)
        local package = opt.package
        local destdir
        local prefixdir = target:prefixdir()
        if target:is_plat("linux", "macosx") then
            if prefixdir then
                destdir = path.join(package:installdir(), prefixdir, target:extraconf("prefixdir", prefixdir, "libdir") or "lib")
            else
                destdir = package:libdir()
            end
        else
            if prefixdir then
                destdir = path.join(package:installdir(), prefixdir, target:extraconf("prefixdir", prefixdir, "bindir") or "bin")
            else
                destdir = package:bindir()
            end
        end
        batchcmds:cp(target:targetfile(), path.join(destdir, target:filename()))
        if os.isfile(target:symbolfile()) then
            batchcmds:cp(target:symbolfile(), path.join(destdir, path.filename(target:symbolfile())))
        end
    end)
rule_end()

-- 添加编译规则
add_rules("gmat.plugin")
-- set_prefixname("lib")

-- 所有插件统一输出到与 CMake 一致的目录
set_targetdir("$(builddir)/$(plat)/$(arch)/plugins")

-- 所有插件公共依赖
add_deps("gmatbase", "gmatutil")

-- 引入所有插件的编译配置
includes("*/xmake.lua")

-- 设置安装路径
set_prefixdir("plugins", {bindir = ".", libdir = "."})
