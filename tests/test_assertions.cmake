# Unit test for args.cmake
#
# Run with:  cmake -P test_xcmake_parse_arguments.cmake
#
# Each test calls a small wrapper function and asserts the resulting variables
# match expected values.  A PASS line is printed per case; a fatal error is
# raised on the first failure.

cmake_minimum_required(VERSION 3.20)

include("${CMAKE_CURRENT_LIST_DIR}/../src/xcmake/xcmake.cmake")

block(SCOPE_FOR VARIABLES)
  set(A 5)
  set(B 6)
  xassert(A LESS B -- "A was >= B")
endblock()

# TODO test failures

message(STATUS "All tests passed!")
