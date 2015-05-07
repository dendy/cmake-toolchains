
# Specify all 3 directories for your setup

# This should point to Yocto root directory
set(YoctoDir "<Path to your Yocto dir>")

# For 64-bit Linux hosts this path ends with: x86_64-linux
set(HostSysrootDir "<Path to your host sysroot>")

# For i.MX6 Foundation this path ends with: mx6s-foundation-revA
# For J6 Neuron this path ends with: dra7xx-neuron-revA
set(TargetSysrootDir "<Path to your target sysroot>")

include("${CMAKE_CURRENT_LIST_DIR}/common.cmake")
