cmake_minimum_required(VERSION 3.18)

project(cmake-repro
	VERSION 0.0.01
	LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED True)

find_program(REFLEX reflex)
find_library(LREFLEX reflex REQUIRED)

add_custom_command(
	OUTPUT lex.yy.cpp lex.yy.h
	COMMAND "${REFLEX}" --header-file "${CMAKE_SOURCE_DIR}/vellum.l"
	MAIN_DEPENDENCY vellum.l
	DEPENDS "${REFLEX}" token.hpp
	VERBATIM)

add_library(lexer OBJECT)
target_sources(lexer
	PRIVATE
		vellum.l
		${CMAKE_CURRENT_BINARY_DIR}/lex.yy.cpp
	INTERFACE
		FILE_SET HEADERS
		BASE_DIRS
			${CMAKE_CURRENT_BINARY_DIR}
		FILES
			${CMAKE_CURRENT_BINARY_DIR}/lex.yy.h
)

#add_compile_definitions(
#	"TOKEN_HEADER=<${CMAKE_SOURCE_DIR}/token.hpp>"
#)

add_executable(interpreter)
target_sources(interpreter PRIVATE
	ast.hpp token.hpp
	interpreter.cpp
)
target_link_libraries(interpreter
	PUBLIC "${LREFLEX}"
	PRIVATE lexer
)

enable_testing()
add_test(NAME interpreter COMMAND interpreter)
