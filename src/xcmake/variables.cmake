# Variable-related functions

include_guard(GLOBAL)

include(${CMAKE_CURRENT_LIST_DIR}/debug.cmake)

# xcond_set() - Ternary expression set
#
# Examples
# ```cmake
# xcond_set(VAR "${A}" IF A LESS 5 ELSE 5) # VAR is min(A, 5)
# xcond_set(VAR "${A}" IF A LESS 5)  # VAR is A if A < 5 else undefined
# ```
macro(xcond_set VAR)
  block(SCOPE_FOR VARIABLES PROPAGATE _xcs_val _xcs_scope)
    set(_xcs_args "${ARGN}")

    # Check for trailing PARENT_SCOPE
    _ends_with_parent_scope(_xcs_ps "${_xcs_args}")
    set(_xcs_scope "")
    if (_xcs_ps)
      set(_xcs_scope "p")
      list(POP_BACK _xcs_args)
    endif()

    list(LENGTH _xcs_args _xcs_len)

    # Locate the IF keyword
    list(FIND _xcs_args "IF" _xcs_if_pos)
    if (_xcs_if_pos EQUAL -1)
      message(FATAL_ERROR "xcond_set: missing IF keyword")
    endif()

    # Everything before IF is the true-value (may be multi-token)
    set(_xcs_true_val)
    foreach (_xcs_i RANGE 0 ${_xcs_if_pos})
      if (_xcs_i LESS _xcs_if_pos)
        list(GET _xcs_args ${_xcs_i} _xcs_tok)
        list(APPEND _xcs_true_val "${_xcs_tok}")
      endif()
    endforeach()

    # Everything after IF (up to ELSE or end) is the condition
    list(FIND _xcs_args "ELSE" _xcs_else_pos)

    math(EXPR _xcs_cond_start "${_xcs_if_pos} + 1")

    if (_xcs_else_pos EQUAL -1)
      math(EXPR _xcs_cond_end "${_xcs_len} - 1")
    else ()
      math(EXPR _xcs_cond_end "${_xcs_else_pos} - 1")
    endif()

    set(_xcs_cond)
    foreach (_xcs_i RANGE ${_xcs_cond_start} ${_xcs_cond_end})
      list(GET _xcs_args ${_xcs_i} _xcs_tok)
      list(APPEND _xcs_cond "${_xcs_tok}")
    endforeach()

    # Everything after ELSE is the false-value
    if (NOT _xcs_else_pos EQUAL -1)
      set(_xcs_false_val)
      math(EXPR _false_start "${_xcs_else_pos} + 1")
      foreach (_xcs_i RANGE ${_false_start} ${_xcs_len})
        if (_xcs_i LESS _xcs_len)
          list(GET _xcs_args ${_xcs_i} _xcs_tok)
          list(APPEND _xcs_false_val "${_xcs_tok}")
        endif()
      endforeach()
    endif()

    # Evaluate condition and set in appropriate scope
    unset(_xcs_val)
    if (${_xcs_cond})
      set(_xcs_val ${_xcs_true_val})
    elseif (DEFINED _xcs_false_val)
      set(_xcs_val ${_xcs_false_val})
    endif()
  endblock()

  if (DEFINED _xcs_val)
    if (_xcs_scope STREQUAL "p")
      set(${VAR} ${_xcs_val} PARENT_SCOPE)
    else()
      set(${VAR} ${_xcs_val})
    endif()
  endif()

  unset(_xcs_val)
  unset(_xcs_scope)
endmacro()

macro(xcond VAR)
  set(_xc_args "${ARGN}")

  set(_xc_scope "")
  _ends_with_parent_scope(_xc_ps "${_xc_args}")
  if (_xc_ps)
    list(POP_BACK _xc_args)
    set(_xc_scope "p")
  endif()

  if (_xc_scope STREQUAL "p")
    xcond_set(${VAR} TRUE IF ${_xc_args} ELSE FALSE PARENT_SCOPE)
  else ()
    xcond_set(${VAR} TRUE IF ${_xc_args} ELSE FALSE)
  endif()
endmacro()

function(_ends_with_parent_scope OUT_VAR LIST)
  list(LENGTH LIST len)
  if (len GREATER 0)
    math(EXPR last_idx "${len} - 1")
    list(GET LIST ${last_idx} last)
    if (last STREQUAL "PARENT_SCOPE")
      set(${OUT_VAR} TRUE PARENT_SCOPE)
      return()
    endif()
  endif()

  set(${OUT_VAR} FALSE PARENT_SCOPE)
endfunction()
