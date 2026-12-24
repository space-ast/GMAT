-- 添加第三方库配置
add_repositories("gmat-repo repo", {rootdir = os.scriptdir()})

-- 设置 C++ 语言标准
set_languages("c++17")

-- 添加 Unicode 宏定义
add_defines("UNICODE", "_UNICODE", {public = true})

-- 添加依赖库
add_requires("cspice", "xerces-c", "libf2c", "opengl", "glu")
add_requires("gmat-wxwidgets", {alias = "wxwidgets", configs = {shared = true}})

includes("src")
includes("plugins")

-- 打包配置
includes("@builtin/xpack")
if xpack then
    includes("xpack.lua")
end
