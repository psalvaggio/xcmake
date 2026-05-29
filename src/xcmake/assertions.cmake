# Assertion functions

include_guard(GLOBAL)

function(xassert)
  cmake_parse_arguments(PARSE_ARGV 0 ARG "" "" "")

  # Look for a custom failure message
  math(EXPR last_arg_idx "${ARGC} - 1")
  foreach (i RANGE 0 ${last_arg_idx})
    set(arg "${ARGV${i}}")
    if (arg STREQUAL "--")
      math(EXPR EXP "${last_arg_idx} - 1")
      if (NOT i EQUAL ${EXP})
        message(FATAL_ERROR "xassert: -- must be the penultimate argument")
      endif()
      set(CUSTOM_MSG "${ARGV${last_arg_idx}}")
      string(REGEX REPLACE
          ";--;.+$" "" ARG_UNPARSED_ARGUMENTS "${ARG_UNPARSED_ARGUMENTS}"
      )
    endif()
  endforeach()

  # Perform the check
  if (${ARG_UNPARSED_ARGUMENTS})
    return()
  endif()

  # Form the failure message
  if (DEFINED CUSTOM_MSG)
    set(MSG "${CUSTOM_MSG}: ")
  else()
    set(MSG "Assertion failed: ")
  endif()

  string(REPLACE ";" " " ASSERT_STR "${ARGN}")
  string(STRIP "${ASSERT_STR}" ASSERT_STR)
  string(APPEND MSG "${ASSERT_STR}")

  foreach (arg IN LISTS ARGN)
    if (DEFINED ${arg})
      string(APPEND MSG "\n    ${arg}=${${arg}}")
    endif()
  endforeach()
  message(FATAL_ERROR "${MSG}")
endfunction()
