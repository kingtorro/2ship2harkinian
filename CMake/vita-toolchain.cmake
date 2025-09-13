# PS Vita CMake toolchain file

# Check for VITASDK environment variable
if(NOT DEFINED ENV{VITASDK})
    message(FATAL_ERROR "Please define VITASDK environment variable")
endif()

set(VITASDK $ENV{VITASDK})

# Set system name and processor
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_VERSION 1)
set(CMAKE_SYSTEM_PROCESSOR armv7-a)

# Set compiler paths
set(CMAKE_C_COMPILER   "${VITASDK}/bin/arm-vita-eabi-gcc")
set(CMAKE_CXX_COMPILER "${VITASDK}/bin/arm-vita-eabi-g++")
set(CMAKE_AR           "${VITASDK}/bin/arm-vita-eabi-ar")
set(CMAKE_RANLIB       "${VITASDK}/bin/arm-vita-eabi-ranlib")
set(CMAKE_AS           "${VITASDK}/bin/arm-vita-eabi-as")
set(CMAKE_STRIP        "${VITASDK}/bin/arm-vita-eabi-strip")

# Set compiler flags
set(ARCH_FLAGS "-march=armv7-a -mtune=cortex-a9 -mfpu=neon -mfloat-abi=hard")
set(COMMON_FLAGS "${ARCH_FLAGS} -fno-lto -fno-pic -fomit-frame-pointer -ffast-math -ftree-vectorize")
set(OPTIMIZATION_FLAGS "-O3 -g")

set(CMAKE_C_FLAGS   "${COMMON_FLAGS} ${OPTIMIZATION_FLAGS} -std=gnu11" CACHE STRING "C flags")
set(CMAKE_CXX_FLAGS "${COMMON_FLAGS} ${OPTIMIZATION_FLAGS} -std=gnu++17 -fno-exceptions -fno-rtti" CACHE STRING "C++ flags")

# Vita-specific definitions
add_definitions(-D__vita__)
add_definitions(-D__psp2__)
add_definitions(-DVITA)
add_definitions(-DARM)
add_definitions(-D_GNU_SOURCE)

# Set root path for libraries and includes
set(CMAKE_FIND_ROOT_PATH ${VITASDK}/arm-vita-eabi)
set(CMAKE_LIBRARY_PATH ${VITASDK}/arm-vita-eabi/lib)

# Search for programs in the build host directories
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
# Search for libraries and headers in the target directories
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Vita SDK tools
set(VITA_ELF_CREATE "${VITASDK}/bin/vita-elf-create")
set(VITA_ELF_EXPORT "${VITASDK}/bin/vita-elf-export")
set(VITA_LIBS_GEN   "${VITASDK}/bin/vita-libs-gen")
set(VITA_MKSFOEX    "${VITASDK}/bin/vita-mksfoex")
set(VITA_PACK_VPK   "${VITASDK}/bin/vita-pack-vpk")
set(VITA_MAKE_FSELF "${VITASDK}/bin/vita-make-fself")

# Standard Vita SDK include and lib directories
include_directories(SYSTEM
    ${VITASDK}/arm-vita-eabi/include
)

link_directories(
    ${VITASDK}/arm-vita-eabi/lib
)

# Function to create a Vita executable
function(add_vita_executable target)
    add_executable(${target} ${ARGN})

    # Set properties for the executable
    set_target_properties(${target} PROPERTIES
        LINK_FLAGS "-Wl,-q -nostdlib"
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/vita"
    )

    # Link with Vita crt0
    target_link_libraries(${target}
        ${VITASDK}/arm-vita-eabi/lib/crt0.o
    )
endfunction()

# Function to create a self from elf
function(vita_create_self target)
    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${VITA_ELF_CREATE} $<TARGET_FILE:${target}> ${target}.velf
        COMMAND ${VITA_MAKE_FSELF} -c -a 0x2800000000000001 ${target}.velf ${target}.self
    )
endfunction()

# Function to create vpk
function(vita_create_vpk target title titleid)
    vita_create_self(${target})

    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${VITA_MKSFOEX} -s TITLE_ID=${titleid} "${title}" param.sfo
        COMMAND ${VITA_PACK_VPK} -s param.sfo -b ${target}.self ${target}.vpk
    )
endfunction()