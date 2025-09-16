
# Usage example:
# COMPILER=/path/to/gcc-13 cmake -D CMAKE_TOOLCHAIN_FILE=/path/to/linux-gcc.cmake ...

set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_VERSION 1)
set(CMAKE_SYSTEM_PROCESSOR x86_64)

set(GCC_PREFIX "" CACHE STRING "") # Example: /opt/gcc-13/bin/x86_64-pc-linux-gnu-
set(GCC_SUFFIX "" CACHE STRING "") # Example: -13

function(__gcc_setup_toolchain)
	function(error_message)
		message(FATAL_ERROR "Invalid COMPILER path: ($ENV{COMPILER})")
	endfunction()

	set(env_compiler "$ENV{COMPILER}")

	if (env_compiler)
		get_filename_component(compiler_abs_path "${env_compiler}" ABSOLUTE)
		get_filename_component(compiler_name "${compiler_abs_path}" NAME)
		get_filename_component(compiler_dir "${compiler_abs_path}" DIRECTORY)

		string(FIND "${compiler_name}" "-" suffix_pos REVERSE)
		if (suffix_pos EQUAL -1)
			error_message()
		endif()
		string(SUBSTRING "${compiler_name}" 0 ${suffix_pos} name_without_suffix)
		string(FIND "${name_without_suffix}" "gcc" gcc_pos REVERSE)
		if (gcc_pos EQUAL -1)
			error_message()
		endif()

		# all ok, resolve prefix and suffix
		string(SUBSTRING "${compiler_name}" ${suffix_pos} -1 name_suffix)

		if (gcc_pos EQUAL -1)
			set(name_prefix "")
		else()
			string(SUBSTRING "${compiler_name}" 0 ${gcc_pos} name_prefix)
		endif()

		set(GCC_PREFIX "${compiler_dir}/${name_prefix}" CACHE STRING "" FORCE)
		set(GCC_SUFFIX "${name_suffix}" CACHE STRING "" FORCE)
		#message(FATAL_ERROR "GCC_PREFIX=${GCC_PREFIX}; GCC_SUFFIX=${GCC_SUFFIX};")
	endif()

	if (NOT GCC_PREFIX AND NOT GCC_SUFFIX)
		message(FATAL_ERROR
			"Specify path to the gcc compiler in the COMPILER env var:\n"
			"    COMPILER=/path/to/gcc cmake ...\n"
		)
	endif()

	set(env_compiler "${GCC_PREFIX}gcc${GCC_SUFFIX}")

	# re export env variables for the CMake test subproject, which are configured at build time,
	# when no cache variables present
	set(ENV{COMPILER} "${env_compiler}")

	set(CMAKE_C_COMPILER   "${GCC_PREFIX}gcc${GCC_SUFFIX}" PARENT_SCOPE)
	set(CMAKE_CXX_COMPILER "${GCC_PREFIX}g++${GCC_SUFFIX}" PARENT_SCOPE)
	set(CMAKE_ASM_COMPILER "${GCC_PREFIX}gcc${GCC_SUFFIX}" PARENT_SCOPE)
endfunction()

__gcc_setup_toolchain()

set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS} -m64" CACHE STRING "")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -m64" CACHE STRING "")
set(CMAKE_C_LINK_FLAGS   "${CMAKE_C_LINK_FLAGS} -m64" CACHE STRING "")
set(CMAKE_CXX_LINK_FLAGS "${CMAKE_CXX_LINK_FLAGS} -m64" CACHE STRING "")
