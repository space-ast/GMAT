-- windows 下的 debug 模式添加 _d 后缀
if is_plat("windows") and is_mode("debug") then
    set_suffixname("_d")
end

if is_plat("linux") then
    add_rpathdirs("$ORIGIN", "$ORIGIN/../lib")
    -- xpack 安装可执行文件时会先清空其 RPATH/RUNPATH，只重新写入带 installonly 的条目；
    -- 单独再声明一份 installonly 的路径，保证打包后的 GMAT/GmatConsole 也能找到同包内的库。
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
    add_packages("cspice")

target("gmatconsole")
    set_basename("GmatConsole")
    set_kind("binary")
    add_files("console/**.cpp")
    add_includedirs(os.dirs("console/**"), {public = true})
    add_deps("gmatbase", "gmatutil")
    add_packages("cspice")
