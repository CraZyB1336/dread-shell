qt_add_qml_module(dread-fuzzy
  URI Dread.Fuzzy
  VERSION 1.0
  PLUGIN_TARGET dread-fuzzy
  OUTPUT_DIRECTORY "${QML_OUT}/Dread/Fuzzy"
  SOURCES
    fuzzy.hpp fuzzy.cpp
)
target_include_directories(dread-fuzzy PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${PROJECT_SOURCE_DIR}/src/fuzzy
)
target_link_libraries(dread-fuzzy PRIVATE Qt6::Core Qt6::Qml)
target_compile_options(dread-fuzzy PRIVATE -Wall -Wextra)