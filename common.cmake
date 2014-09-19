
# CMake system name must be something like "Linux".
# This is important for cross-compiling.

set(SystemIncludeFlag "-isystem${YoctoDir}/toolchains/arm-linux-gnueabihf/include")
set(LinkDirFlag       "-L${YoctoDir}/toolchains/arm-linux-gnueabihf/lib")
set(RpathLinkFlag     "-Wl,-rpath-link,${YoctoDir}/toolchains/arm-linux-gnueabihf/lib")

set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)

set(CMAKE_C_COMPILER   "${YoctoDir}/toolchains/bin/arm-linux-gnueabihf-gcc")
set(CMAKE_CXX_COMPILER "${YoctoDir}/toolchains/bin/arm-linux-gnueabihf-g++")
set(CMAKE_AR           "${YoctoDir}/toolchains/bin/arm-linux-gnueabihf-ar" CACHE FILEPATH "" FORCE)

set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS}   -march=armv7-a -marm -mthumb-interwork -mfloat-abi=hard -mfpu=neon -mtune=cortex-a15 --sysroot=${TargetSysrootDir} ${SystemIncludeFlag} -fstack-protector -O2 -pipe -feliminate-unused-debug-types" CACHE STRING "")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=armv7-a -marm -mthumb-interwork -mfloat-abi=hard -mfpu=neon -mtune=cortex-a15 --sysroot=${TargetSysrootDir} ${SystemIncludeFlag} -fstack-protector -O2 -pipe -feliminate-unused-debug-types -fpermissive" CACHE STRING "")
set(CMAKE_C_FLAGS_RELEASE   "${CMAKE_C_FLAGS_RELEASE}   -DNDEBUG" CACHE STRING "")
set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} -DNDEBUG" CACHE STRING "")
set(CMAKE_C_LINK_FLAGS   "${CMAKE_C_LINK_FLAGS}   -march=armv7-a -marm -mthumb-interwork -mfloat-abi=hard -mfpu=neon -mtune=cortex-a15  --sysroot=${TargetSysrootDir} ${SystemIncludeFlag} -fstack-protector ${LinkDirFlag} ${RpathLinkFlag} -Wl,-O1 -Wl,--hash-style=gnu" CACHE STRING "")
set(CMAKE_CXX_LINK_FLAGS "${CMAKE_CXX_LINK_FLAGS} -march=armv7-a -marm -mthumb-interwork -mfloat-abi=hard -mfpu=neon -mtune=cortex-a15  --sysroot=${TargetSysrootDir} ${SystemIncludeFlag} -fstack-protector -O2 -pipe -g -feliminate-unused-debug-types -fpermissive ${LinkDirFlag} ${RpathLinkFlag} -Wl,-O1 -Wl,--hash-style=gnu" CACHE STRING "")

# only search in the paths provided so cmake doesnt pick
# up libraries and tools from the native build machine
set(CMAKE_FIND_ROOT_PATH "${TargetSysrootDir}" "${HostSysrootDir}")
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

# Use qt.conf settings
configure_file("${CMAKE_CURRENT_LIST_DIR}/qt.conf.in" "${CMAKE_BINARY_DIR}/qt.conf")
set(ENV{PKG_CONFIG_LIBDIR} "${TargetSysrootDir}/usr/lib/pkgconfig")
set(ENV{QT_CONF_PATH} "${CMAKE_BINARY_DIR}/qt.conf")
set(OE_QMAKE_PATH_EXTERNAL_HOST_BINS "${HostSysrootDir}/usr/bin/qt5" CACHE PATH "" FORCE)

# We need to set the rpath to the correct directory as cmake does not provide any
# directory as rpath by default
set(CMAKE_INSTALL_RPATH)

# Use native cmake modules
set(CMAKE_MODULE_PATH "${TargetSysrootDir}/pas/share/cmake/Modules/")

# add for non /usr/lib libdir, e.g. /usr/lib64
set(CMAKE_LIBRARY_PATH "/pas/lib" "/lib")
