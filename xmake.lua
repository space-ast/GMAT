-- 添加第三方库配置
add_repositories("gmat-repo repo", {rootdir = os.scriptdir()})

-- 设置 C++ 语言标准
set_languages("c++17")

-- 添加 Unicode 宏定义
add_defines("UNICODE", "_UNICODE", {public = true})

-- 64 位平台上 DE 文件头的结构按 32 位整数布局读取，
-- 避免 LP64 下 long 占 8 字节导致 DE 文件头解析失败
if is_arch("x64", "x86_64", "arm64", "arm64-v8a") then
    add_defines("USE_64_BIT_LONGS")
end

-- 添加 linux pthread 和 dl 库链接
if is_plat("linux") then
    add_syslinks("pthread", "dl")
end

-- 添加依赖库
add_requires("cspice", "xerces-c", "libf2c", "opengl", "glu")
add_requires("gmat-wxwidgets", {alias = "wxwidgets", configs = {shared = true}})

includes("src")
includes("plugins")

-- 临时验证：关闭安装阶段的包库过滤，确认能否让 libjpeg.so.62 进入 Linux 发布包。
if is_plat("linux") then
    set_policy("install.strip_packagelibs", false)
end

-- 打包配置
includes("@builtin/xpack")
if xpack then
    includes("xpack.lua")
end
