include_guard(GLOBAL)

include(${CMAKE_CURRENT_LIST_DIR}/variables.cmake)

# xcmake_parse_arguments
#
# A more expressive syntax for specifying named arguments to a function
#
# Examples:
# ```cmake
# function(my_func)
#   xcmake_parse_arguments("
#       VERBOSE: bool,
#       NAME: str,
#       ALIAS: str?,
#       FILES: list[str],
#   " ${ARGN})
#   message(STATUS
#       "VERBOSE=${VERBOSE} NAME=${NAME} ALIAS=${ALIAS} FILES=${FILES}"
#   )
# endfunction()
#
# my_func(NAME "test" ALIAS "my_test" FILES a.cpp b.cpp)
# # VERBOSE= NAME=test ALIAS=my_test FILES=a.cpp;b.cpp
function(xcmake_parse_arguments PARAM_SPEC)
  # Parse the spec string into categorized CMake lists.
  set(options "")
  set(one_value_args "")
  set(multi_value_args "")
  set(required "")
 
  # Split on newlines; handle both \n and CMake's semicolon list separator.
  string(REPLACE "\n" ";" lines "${PARAM_SPEC}")
 
  foreach (line IN LISTS lines)
    # Drop trailing comma, strip whitespace.
    string(REPLACE "," "" line "${line}")
    string(STRIP "${line}" line)
 
    if (line STREQUAL "")
      continue()
    endif()
 
    # Split name from type+constraints at the first ":".
    string(FIND "${line}" ":" colon_pos)
    if (colon_pos EQUAL -1)
      message(FATAL_ERROR
          "xcmake_parse_arguments: malformed parameter spec line "
          "(missing ':'): '${line}'"
      )
    endif()
 
    string(SUBSTRING "${line}" 0 ${colon_pos} param_name)
    string(STRIP "${param_name}" param_name)
 
    if ("${param_name}" STREQUAL "")
      message(FATAL_ERROR
          "xcmake_parse_arguments: empty parameter name in spec line: "
          "'${line}'"
      )
    endif()
 
    math(EXPR after_colon "${colon_pos} + 1")
    string(SUBSTRING "${line}" ${after_colon} -1 type_part)
    string(STRIP "${type_part}" type_part)
    string(TOLOWER "${type_part}" type_part)
 
    # Classify the type.
    if ("${type_part}" STREQUAL "bool")
      list(APPEND options "${param_name}")
 
    elseif ("${type_part}" STREQUAL "str")
      list(APPEND one_value_args "${param_name}")
      list(APPEND required  "${param_name}")
 
    elseif ("${type_part}" STREQUAL "str?")
      list(APPEND one_value_args "${param_name}")
 
    elseif ("${type_part}" STREQUAL "list[str]")
      list(APPEND multi_value_args "${param_name}")
      list(APPEND required  "${param_name}")

    elseif ("${type_part}" STREQUAL "list[str]?")
      list(APPEND multi_value_args "${param_name}")
 
    else ()
      message(FATAL_ERROR
          "xcmake_parse_arguments: unknown type '${type_part}' for "
          "parameter '${param_name}'. Supported types: "
          "'bool' | 'str' | 'str?' | 'list[str]' | 'list[str]?'"
      )
    endif()
  endforeach()
 
  # Delegate to cmake_parse_arguments (prefix _XPA).
  cmake_parse_arguments(
      _XPA "${options}" "${one_value_args}" "${multi_value_args}" ${ARGN}
  )
 
  if (DEFINED _XPA_UNPARSED_ARGUMENTS
      AND NOT "${_XPA_UNPARSED_ARGUMENTS}" STREQUAL "")
    message(WARNING
        "xcmake_parse_arguments: unrecognised arguments will be ignored: "
        "${_XPA_UNPARSED_ARGUMENTS}"
    )
  endif()
 
  # Validate and promote variables into the caller's scope.
 
  # bool params -> TRUE / FALSE
  foreach (name IN LISTS options one_value_args multi_value_args)
    xcond(defined DEFINED _XPA_${name})
    set(val "${_XPA_${name}}")

    # Required check
    if ("${name}" IN_LIST required AND NOT defined)
      message(FATAL_ERROR
          "xcmake_parse_arguments: required parameter '${name}' was not "
          "provided"
      )
    endif()

    xcond_set(${name} "${val}" IF defined PARENT_SCOPE)
  endforeach()
endfunction()
