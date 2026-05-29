# Unit test for args.cmake
#
# Run with:  cmake -P test_xcmake_parse_arguments.cmake
#
# Each test calls a small wrapper function and asserts the resulting variables
# match expected values.  A PASS line is printed per case; a fatal error is
# raised on the first failure.

cmake_minimum_required(VERSION 3.20)

include("${CMAKE_CURRENT_LIST_DIR}/../src/xcmake/xcmake.cmake")

# ---------------------------------------------------------------------------
# Test 1 - basic usage: all types, all params provided
# ---------------------------------------------------------------------------
function(_test_basic)
    xcmake_parse_arguments("
        VERBOSE: bool,
        NAME: str,
        ALIAS: str?,
        FILES: list[str],
    " ${ARGN})
    xcond_set(VERBOSE "${VERBOSE}" IF DEFINED VERBOSE PARENT_SCOPE)
    xcond_set(NAME "${NAME}" IF DEFINED NAME PARENT_SCOPE)
    xcond_set(ALIAS "${ALIAS}" IF DEFINED ALIAS PARENT_SCOPE)
    xcond_set(FILES "${FILES}" IF DEFINED FILES PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_basic(NAME "test" ALIAS "my_test" FILES a.cpp b.cpp)
  xassert(DEFINED VERBOSE -- "basic/VERBOSE-absent")
  xassert("${NAME}" STREQUAL "test" -- "basic/NAME")
  xassert("${ALIAS}" STREQUAL "my_test" -- "basic/ALIAS")
  xassert("${FILES}" STREQUAL "a.cpp;b.cpp" -- "basic/FILES")
endblock()

# ---------------------------------------------------------------------------
# Test 2 - bool flag present / absent
# ---------------------------------------------------------------------------
function(_test_bool_flag)
    xcmake_parse_arguments("VERBOSE: bool," ${ARGN})
    set(VERBOSE "${VERBOSE}" PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_bool_flag(VERBOSE)
  xassert(VERBOSE -- "bool/flag-present")
endblock()

block(SCOPE_FOR VARIABLES)
  _test_bool_flag()
  xassert(NOT VERBOSE -- "bool/flag-absent")
endblock()

# ---------------------------------------------------------------------------
# Test 3 - optional str absent -> undefined
# ---------------------------------------------------------------------------
function(_test_optional_absent)
    xcmake_parse_arguments("
        NAME: str,
        ALIAS: str?
    " ${ARGN})
    set(NAME  "${NAME}"  PARENT_SCOPE)
    xcond_set(ALIAS "${ALIAS}" IF DEFINED ALIAS PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_optional_absent(NAME "hello")
  xassert(NAME STREQUAL "hello" -- "optional/name-eq")
  xassert(NOT DEFINED ALIAS -- "optional/alias-absent")
endblock()

# ---------------------------------------------------------------------------
# Test 4 - list[str] with multiple elements
# ---------------------------------------------------------------------------
function(_test_list)
    xcmake_parse_arguments("FILES: list[str]," ${ARGN})
    set(FILES "${FILES}" PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_list(FILES one.cpp two.cpp three.cpp)
  xassert(FILES STREQUAL "one.cpp;two.cpp;three.cpp" -- "list/three-elements")
endblock()

# ---------------------------------------------------------------------------
# Test 6 - optional list field
# ---------------------------------------------------------------------------
function(_test_optional_list)
    xcmake_parse_arguments("OPT: list[str]?," ${ARGN})
    xcond_set(OPT "${OPT}" IF DEFINED OPT PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_optional_list(OPT "value")
  xassert(DEFINED OPT -- "optional-list/1-val-defined")
  xassert(OPT STREQUAL "value" -- "optional-list/1-val-eq")
endblock()

block(SCOPE_FOR VARIABLES)
  _test_optional_list(OPT value1 value2)
  xassert(DEFINED OPT -- "optional-list/2-val-defined")
  xassert(OPT STREQUAL "value1;value2" -- "optional-list/2-val-eq")
endblock()

block(SCOPE_FOR VARIABLES)
  _test_optional_list()
  xassert(NOT DEFINED OPT -- "optional-list/missing")
endblock()

# ---------------------------------------------------------------------------
# Test 7 - unrecognised argument produces a WARNING (non-fatal); known
#          values still parse correctly.
# ---------------------------------------------------------------------------
function(_test_unknown_arg)
    xcmake_parse_arguments("NAME: str," ${ARGN})
    set(NAME "${NAME}" PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_unknown_arg(NAME "ok" UNKNOWN_KEY "ignored")
  xassert(NAME STREQUAL "ok" -- "unknown-arg/known-value-unaffected")
endblock()

# ---------------------------------------------------------------------------
# Test 8 - multiple bool flags
# ---------------------------------------------------------------------------
function(_test_multi_bool)
    xcmake_parse_arguments([=[
        VERBOSE: bool,
        DRY_RUN: bool,
        FORCE: bool,
    ]=] ${ARGN})
    set(VERBOSE "${VERBOSE}" PARENT_SCOPE)
    set(DRY_RUN "${DRY_RUN}" PARENT_SCOPE)
    set(FORCE   "${FORCE}"   PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_multi_bool(DRY_RUN FORCE)
  xassert(NOT VERBOSE -- "multi-bool/verbose-absent")
  xassert(DRY_RUN -- "multi-bool/dry-run-present")
  xassert(FORCE -- "multi-bool/force-present")
endblock()

message(STATUS "All tests passed!")
