-- windows 下的 debug 模式添加 _d 后缀
if is_plat("windows") and is_mode("debug") then
    set_suffixname("_d")
end

if is_plat("linux") then
    add_rpathdirs("$ORIGIN", "$ORIGIN/../lib")
    add_rpathdirs("$ORIGIN", "$ORIGIN/../lib", {installonly = true})
end

target("gmatutil")
    set_basename("GmatUtil")
    set_kind("shared")
    add_files("gmatutil/**.cpp")
    remove_files("gmatutil/util/ArrayTemplate.cpp")
    remove_files("gmatutil/util/TableTemplate.cpp")
    add_includedirs(os.dirs("gmatutil/**"), {public = true})
    add_defines("_DYNAMICLINK", "EXP_STL", {public = true})
    add_defines("GMATUTIL_EXPORTS")

target("gmatbase")
    set_basename("GmatBase")
    set_kind("shared")
    add_files("base/**.cpp")
    add_files("base/**.c")
    remove_files("base/factory/AssetFactory.cpp")
    remove_files("base/forcemodel/EventModel.cpp")
    remove_files("base/propagator/Cowell.cpp")
    remove_files("base/subscriber/OpenGlPlot.cpp")
    add_includedirs(os.dirs("base/**"), {public = true})
    add_defines("_DYNAMICLINK", "EXP_STL", {public = true})
    add_defines("GMAT_EXPORTS")
    add_defines("__USE_SPICE__", {public = true})
    add_packages("cspice", {public = true})
    add_packages("xerces-c", "libf2c")
    if is_plat("windows") then
        add_syslinks("ws2_32.lib")
    end
    add_deps("gmatutil")
    

if is_plat("linux") then
    -- 仅作为发布包的库收集节点：不参与编译，只把 libjpeg 包库交给 xpack。
    target("gmat-libjpeg-runtime")
        set_kind("headeronly")
        add_packages("libjpeg")
        set_policy("install.strip_packagelibs", false)
end

target("gmat")
    set_basename("GMAT")
    set_kind("binary")
    add_files("gui/**.cpp")
    if is_plat("windows", "mingw") then
        add_files("gui/**.rc")
    end
    remove_files("gui/app/GmatSocketServer.cpp")
    remove_files("gui/rendering/LoadPOV.cpp")
    remove_files("gui/subscriber/MdiChildTrajFrame.cpp")
    remove_files("gui/subscriber/OpenGlOptionDialog.cpp")
    add_includedirs(os.dirs("gui/**"), {public = true})
    add_defines("__USE_STC_EDITOR__")
    add_packages("wxwidgets", "opengl", "glu")
    if is_plat("windows") then
        add_syslinks("gdi32")
        -- 将 wxWidgets 通过链接器指令生成的 Common Controls 6 清单嵌入 exe，
        -- 避免打包时遗漏同目录下自动生成的 .manifest 文件
        add_ldflags("/MANIFEST:EMBED")
    end
    add_deps("gmatbase", "gmatutil")
    if is_plat("linux") then
        add_deps("gmat-libjpeg-runtime")
        -- 目标级 ldflags 排在包级 ldflags 之后，覆盖 wxWidgets 配方注入的
        -- -Wl,--no-as-needed，避免把 libffi 等传递依赖写进 GMAT 的 NEEDED。
        add_ldflags("-Wl,--as-needed")
    end
    add_packages("cspice")

target("gmatconsole")
    set_basename("GmatConsole")
    set_kind("binary")
    add_files("console/**.cpp")
    add_includedirs(os.dirs("console/**"), {public = true})
    add_deps("gmatbase", "gmatutil")
    add_packages("cspice")
