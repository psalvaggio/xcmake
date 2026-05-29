# Unit test for variables.cmake
#
# Run with:  cmake -P test_xcmake_parse_arguments.cmake

cmake_minimum_required(VERSION 3.20)

include("${CMAKE_CURRENT_LIST_DIR}/../src/xcmake/xcmake.cmake")

# ---------------------------------------------------------------------------
# xcond_set: Trivial if/else
# ---------------------------------------------------------------------------

block(SCOPE_FOR VARIABLES)
  xcond_set(A 1 IF TRUE ELSE 2)
  xassert(A EQUAL 1)
  xcond_set(A 1 IF FALSE ELSE 2)
  xassert(A EQUAL 2)
endblock()

# ---------------------------------------------------------------------------
# xcond_set: Test no else
# ---------------------------------------------------------------------------

block(SCOPE_FOR VARIABLES)
  xcond_set(A 1 IF FALSE)
  xassert(NOT DEFINED A)
  set(A 1)
  xcond_set(A 2 IF FALSE)
  xassert(A EQUAL 1)
  xcond_set(A 2 IF TRUE)
  xassert(A EQUAL 2)
endblock()

# ---------------------------------------------------------------------------
# xcond_set: Test variable-based if/else
# ---------------------------------------------------------------------------

block(SCOPE_FOR VARIABLES)
  set(A 1)
  set(B 0)
  xcond_set(C 5 IF A LESS B ELSE 4)
  xassert(C EQUAL 4)
  xcond_set(C 5 IF A GREATER B ELSE 4)
  xassert(C EQUAL 5)
  
  xcond_set(D 5 IF A LESS B)
  xassert(NOT DEFINED D)
  xcond_set(D 5 IF A GREATER B)
  xassert(D EQUAL 5)
endblock()

# ---------------------------------------------------------------------------
# xcond_set: Test list-based if/else
# ---------------------------------------------------------------------------

block(SCOPE_FOR VARIABLES)
  set(A a b c)
  # xcond_set(B 1 IF A STREQUAL "a;b;c") # this doesn't work (macro limitation)!
  # xassert(B EQUAL 1)
  xcond_set(C 1 IF A STREQUAL A)
  xassert(C EQUAL 1)
endblock()

# ---------------------------------------------------------------------------
# xcond_set: PARENT_SCOPE tests
# ---------------------------------------------------------------------------

function(_test_xcond_set_scope)
  xcond_set(A 1 IF TRUE)
  xcond_set(B 1 IF TRUE PARENT_SCOPE)
  xcond_set(C 1 IF FALSE ELSE 2)
  xcond_set(D 1 IF FALSE ELSE 2 PARENT_SCOPE)
endfunction()

block(SCOPE_FOR VARIABLES)
  _test_xcond_set_scope()
  xassert(NOT DEFINED A)
  xassert(B EQUAL 1)
  xassert(NOT DEFINED C)
  xassert(D EQUAL 2)
endblock()

# TODO: xcond tests

message(STATUS "All tests passed!")
