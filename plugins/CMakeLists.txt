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

# Root plugin
set(QML_OUT "${CMAKE_BINARY_DIR}/qml")

# Subdirectories
add_subdirectory(src/files) # Directory
add_subdirectory(src/fuzzy) # Fuzzy

install(DIRECTORY "${QML_OUT}/Dread" DESTINATION "${INSTALL_QMLDIR}")
