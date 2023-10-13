
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

set(XLNX_SDK "" CACHE PATH "")

function(__setup_toolchain)
	set(sdk_dir "$ENV{XLNX_SDK}")
	if (sdk_dir)
		set(XLNX_SDK "${sdk_dir}" CACHE PATH "" FORCE)
	endif()
	if (NOT XLNX_SDK)
		message(FATAL_ERROR
			"Specify path to the PetaLinux BSP SDK in environment variable: XLNX_SDK=/path/to/petalinux/bsp/images/linux/sdk\n"
			"To build PetaLinux SDK:\n"
			"    petalinux-build --sdk\n"
			"    petalinux-package --sysroot\n"
		)
	endif()

	set(host_sysroot   "${XLNX_SDK}/sysroots/x86_64-petalinux-linux")
	set(target_sysroot "${XLNX_SDK}/sysroots/cortexa72-cortexa53-xilinx-linux")
	set(toolchain_prefix "${host_sysroot}/usr/bin/aarch64-xilinx-linux/aarch64-xilinx-linux-")

	set(CMAKE_C_COMPILER   "${toolchain_prefix}gcc" PARENT_SCOPE)
	set(CMAKE_CXX_COMPILER "${toolchain_prefix}g++" PARENT_SCOPE)
	set(CMAKE_ASM_COMPILER "${toolchain_prefix}gcc" PARENT_SCOPE)

	set(CMAKE_AR "${toolchain_prefix}gcc-ar" CACHE PATH "")

	# only search in the paths provided so cmake doesnt pick
	# up libraries and tools from the native build machine
	set(CMAKE_FIND_ROOT_PATH "${target_sysroot}" "${host_sysroot}" PARENT_SCOPE)
	set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY PARENT_SCOPE)
	set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM BOTH PARENT_SCOPE)
	set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY PARENT_SCOPE)
	set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY PARENT_SCOPE)
	set(CMAKE_PROGRAM_PATH "/")

	# extend list of cmake modules
	set(module_path CMAKE_MODULE_PATH "${target_sysroot}/usr/share/cmake/Modules/")
	set(CMAKE_MODULE_PATH "${module_path}" PARENT_SCOPE)

	# populate compiler and linker flags
	set(common_flags
		-mcpu=cortex-a72.cortex-a53
		-march=armv8-a+crc
		-fstack-protector-strong
		-Wformat
		-Wformat-security
		-Werror=format-security
		--sysroot=${target_sysroot}
		-pipe
		-feliminate-unused-debug-types
		-fdebug-prefix-map=${target_sysroot}=
		-fmacro-prefix-map=${target_sysroot}=
		-fdebug-prefix-map=${host_sysroot}=
	)

	function(export_flags var)
		set(all_flags ${common_flags} ${ARGN})
		list(JOIN all_flags " " flags_str)
		set(${var} "${flags_str}" CACHE STRING "")
	endfunction()

	export_flags(CMAKE_C_FLAGS
	)

	export_flags(CMAKE_CXX_FLAGS
		-fvisibility-inlines-hidden
	)

	export_flags(CMAKE_ASM_FLAGS
	)

	export_flags(CMAKE_C_LINK_FLAGS
		-Wl,-O1
		-Wl,--hash-style=gnu
		-Wl,--as-needed
		-Wl,-z,relro,-z,now
	)

	export_flags(CMAKE_CXX_LINK_FLAGS
		-fvisibility-inlines-hidden
		-Wl,-O1
		-Wl,--hash-style=gnu
		-Wl,--as-needed
		-Wl,-z,relro,-z,now
	)

	set(release_flags
		-O2
		-D_FORTIFY_SOURCE=2
		-DNDEBUG
	)
	list(JOIN release_flags " " release_flags_str)
	set(CMAKE_C_FLAGS_RELEASE   "${release_flags_str}" CACHE STRING "")
	set(CMAKE_CXX_FLAGS_RELEASE "${release_flags_str}" CACHE STRING "")
	set(CMAKE_ASM_FLAGS_RELEASE "${release_flags_str}" CACHE STRING "")
endfunction()

__setup_toolchain()

set(CMAKE_C_COMPILER_LAUNCHER)
set(CMAKE_CXX_COMPILER_LAUNCHER)

set(CMAKE_INSTALL_RPATH)

set(CMAKE_BUILD_RPATH_USE_ORIGIN ON)

set(CMAKE_LIBRARY_PATH /usr/lib /lib)

list(APPEND CMAKE_C_IMPLICIT_INCLUDE_DIRECTORIES /usr/include)
list(APPEND CMAKE_CXX_IMPLICIT_INCLUDE_DIRECTORIES /usr/include)
