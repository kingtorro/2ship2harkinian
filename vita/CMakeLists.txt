# PS Vita specific build configuration

if(NOT VITA AND NOT CMAKE_SYSTEM_NAME STREQUAL "Generic")
    message(FATAL_ERROR "This CMakeLists.txt is for PS Vita builds only")
endif()

# Set Vita app information
set(VITA_APP_NAME "2Ship2Harkinian")
set(VITA_TITLEID "2S2H00001")
set(VITA_VERSION "02.00")

# Memory settings for extended memory mode
set(VITA_MKSFOEX_FLAGS "-d ATTRIBUTE2=12")

# Create the main executable
add_vita_executable(2ship.elf
    ${2SHIP_SOURCES}
)

# Link libraries
target_link_libraries(2ship.elf
    ${VITA_PLATFORM_LIBS}
    libultraship
    mm
    # Other project libraries
)

# Create SELF from ELF
add_custom_command(TARGET 2ship.elf POST_BUILD
    COMMAND ${VITA_ELF_CREATE} 2ship.elf 2ship.velf
    COMMAND ${VITA_MAKE_FSELF} -c -a 0x2800000000000001 2ship.velf eboot.bin
)

# Create param.sfo
add_custom_command(TARGET 2ship.elf POST_BUILD
    COMMAND ${VITA_MKSFOEX} -s TITLE_ID=${VITA_TITLEID} ${VITA_MKSFOEX_FLAGS} "${VITA_APP_NAME}" param.sfo
)

# Package VPK
add_custom_command(TARGET 2ship.elf POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/vita_tmp
    COMMAND ${CMAKE_COMMAND} -E copy eboot.bin ${CMAKE_BINARY_DIR}/vita_tmp/
    COMMAND ${CMAKE_COMMAND} -E copy param.sfo ${CMAKE_BINARY_DIR}/vita_tmp/sce_sys/
    COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/vita/sce_sys ${CMAKE_BINARY_DIR}/vita_tmp/sce_sys
    COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/assets ${CMAKE_BINARY_DIR}/vita_tmp/assets
    COMMAND ${VITA_PACK_VPK} -s ${CMAKE_BINARY_DIR}/vita_tmp/sce_sys/param.sfo -b ${CMAKE_BINARY_DIR}/vita_tmp/eboot.bin
        -a ${CMAKE_BINARY_DIR}/vita_tmp/assets=assets
        ${CMAKE_BINARY_DIR}/2ship2harkinian.vpk
    COMMENT "Creating VPK package"
)

# Custom target for VPK
add_custom_target(vpk
    DEPENDS 2ship.elf
    COMMENT "Building PS Vita VPK package"
)