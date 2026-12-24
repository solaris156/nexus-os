cmake_minimum_required(VERSION 3.16)
project(nexus-app-manager LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(PkgConfig REQUIRED)
pkg_check_modules(SDL2 REQUIRED IMPORTED_TARGET sdl2)
pkg_check_modules(SDL2_TTF REQUIRED IMPORTED_TARGET SDL2_ttf)

add_executable(nexus-app-manager-ui main.cpp)
target_link_libraries(nexus-app-manager-ui PRIVATE PkgConfig::SDL2 PkgConfig::SDL2_TTF)
install(TARGETS nexus-app-manager-ui RUNTIME DESTINATION bin)
install(PROGRAMS nexus-apps DESTINATION bin)
