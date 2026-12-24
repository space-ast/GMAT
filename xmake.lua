-- 添加第三方库配置
add_repositories("gmat-repo repo", {rootdir = os.scriptdir()})

-- 设置 C++ 语言标准
set_languages("c++17")

-- 添加 Unicode 宏定义
add_defines("UNICODE", "_UNICODE", {public = true})

-- 64 位平台上与 CMake 构建保持一致：DE 文件头的结构按 32 位整数布局读取，
-- 否则 LP64 下 long 占 8 字节会导致 DE 文件头解析失败
if is_arch("x64", "x86_64", "arm64", "arm64-v8a") then
    add_defines("USE_64_BIT_LONGS")
end

-- glibc 2.34 之前 libpthread/libdl 还没有合并进 libc，
-- manylinux2014 等使用旧 glibc 的构建环境需要显式链接，否则 libGmatBase.so 的依赖无法被最终可执行文件解析
if is_plat("linux") then
    add_syslinks("pthread", "dl")
end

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
