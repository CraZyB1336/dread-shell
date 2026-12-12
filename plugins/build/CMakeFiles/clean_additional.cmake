# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles/dread-native_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/dread-native_autogen.dir/ParseCache.txt"
  "CMakeFiles/dread-plugin_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/dread-plugin_autogen.dir/ParseCache.txt"
  "dread-native_autogen"
  "dread-plugin_autogen"
  )
endif()
