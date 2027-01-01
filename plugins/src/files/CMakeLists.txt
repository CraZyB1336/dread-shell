qt_add_qml_module(dread-directory
  URI Dread.Directory
  VERSION 1.0
  PLUGIN_TARGET dread-directory
  OUTPUT_DIRECTORY "${QML_OUT}/Dread/Directory"
  SOURCES
    fileentry.hpp
    folderwatcher.hpp folderwatcher.cpp
    filesort.hpp filesort.cpp
    directorylister.hpp directorylister.cpp
    directorymodel.hpp directorymodel.cpp
    filechooserportal.hpp filechooserportal.cpp
    filemanager1.hpp filemanager1.cpp
    fileoperations.hpp fileoperations.cpp
)
target_include_directories(dread-directory PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${PROJECT_SOURCE_DIR}/src/files
)
target_link_libraries(dread-directory PRIVATE Qt6::Core Qt6::Qml Qt6::Concurrent Qt6::DBus Qt6::Gui)
target_compile_options(dread-directory PRIVATE -Wall -Wextra)