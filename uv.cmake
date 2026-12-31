# SPDX-License-Identifier: MIT
# Retain libuv's Linux ABI for consumers. Use its Unix pipes for notifications.
function(guest_uv)
    get_target_property(src cmlibuv SOURCE_DIR)
    target_sources(cmlibuv PRIVATE "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/poll.c")
    set_source_files_properties("${src}/src/unix/core.c" TARGET_DIRECTORY cmlibuv
        PROPERTIES COMPILE_OPTIONS "-include;${CMAKE_CURRENT_FUNCTION_LIST_DIR}/child_wait.h")
    set_source_files_properties("${src}/src/unix/linux.c" TARGET_DIRECTORY cmlibuv
        PROPERTIES COMPILE_DEFINITIONS "epoll_create1=edos_create;epoll_ctl=edos_ctl;epoll_pwait=edos_wait")
    set_source_files_properties("${src}/src/unix/async.c" TARGET_DIRECTORY cmlibuv
        PROPERTIES COMPILE_OPTIONS "-include;${CMAKE_CURRENT_FUNCTION_LIST_DIR}/async.h")
endfunction()
if(CMAKE_PROJECT_NAME STREQUAL "CMake" AND PROJECT_SOURCE_DIR STREQUAL CMAKE_SOURCE_DIR)
    cmake_language(DEFER CALL guest_uv)
endif()

# EFI64-DOS reports its own release through uname. Its /proc/meminfo uses
# named fields even on 0.x releases. Compile a local copy of KWSys.
function(guest_meminfo)
    get_target_property(dir cmsys SOURCE_DIR)
    get_target_property(sources cmsys SOURCES)
    set(src "${dir}/SystemInformation.cxx")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${src}")
    file(READ "${src}" text)
    string(REPLACE "if (linuxMajor >= 3 || ((linuxMajor >= 2) && (linuxMinor >= 6)))"
                   "if (true) /* EDOS named fields */" text "${text}")
    set(patched "${CMAKE_BINARY_DIR}/edos/SystemInformation.cxx")
    file(CONFIGURE OUTPUT "${patched}" CONTENT "${text}" @ONLY)
    list(FILTER sources EXCLUDE REGEX "(^|/)SystemInformation[.]cxx$")
    set_property(TARGET cmsys PROPERTY SOURCES "${sources};${patched}")
    set_property(SOURCE "${patched}" TARGET_DIRECTORY cmsys PROPERTY INCLUDE_DIRECTORIES "${dir}")
endfunction()
if(CMAKE_PROJECT_NAME STREQUAL "CMake" AND PROJECT_SOURCE_DIR STREQUAL CMAKE_SOURCE_DIR)
    cmake_language(DEFER CALL guest_meminfo)
endif()
