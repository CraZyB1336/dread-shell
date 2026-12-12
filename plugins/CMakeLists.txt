cmake_minimum_required(VERSION 3.21)
project(dread-plugin LANGUAGES CXX)
set(CMAKE_CXX_STANDARD_INCLUDE_DIRECTORIES ${CMAKE_CXX_IMPLICIT_INCLUDE_DIRECTORIES})
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Core Gui Qml Concurrent DBus)
qt_standard_project_setup() # applies QT's default recs.
if(QT_KNOWN_POLICY_QTP0001)
  qt_policy(SET QTP0001 NEW)
endif()

set(INSTALL_QMLDIR "${QT6_INSTALL_QML}" CACHE STRING "QML install dir")

set(MODULE_OUT "${CMAKE_BINARY_DIR}/qml/Dread")

qt_add_qml_module(dread-plugin
  URI Dread
  VERSION 1.0
  PLUGIN_TARGET dread-native
  OUTPUT_DIRECTORY "${MODULE_OUT}"
  SOURCES
    src/files/fileentry.hpp
    src/files/directorylister.hpp src/files/directorylister.cpp
    src/files/directorymodel.hpp src/files/directorymodel.cpp
)

target_include_directories(dread-plugin PRIVATE src/files)
target_link_libraries(dread-plugin PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Concurrent Qt6::DBus)
target_compile_options(dread-plugin PRIVATE -Wall -Wextra)
install(DIRECTORY "${MODULE_OUT}" DESTINATION "${INSTALL_QMLDIR}")