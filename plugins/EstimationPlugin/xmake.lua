target("GmatEstimation")
    set_kind("shared")
    add_files("src/base/**.cpp")
    -- 该文件未列入 CMake 的 PLUGIN_SRCS，保持与 CMake 构建一致
    remove_files("src/base/hardware/Oscillator.cpp")
    add_includedirs(os.dirs("src/base/**"), {public = true})
    add_defines("ESTIMATION_EXPORTS")
    add_packages("xerces-c")
    if is_plat("windows") then
        add_syslinks("ws2_32")
    end
