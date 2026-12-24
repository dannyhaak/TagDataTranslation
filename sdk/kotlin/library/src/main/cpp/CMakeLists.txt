cmake_minimum_required(VERSION 3.22)
project(tdtjni C)

add_library(tdtjni SHARED tdtjni.c)
target_compile_options(tdtjni PRIVATE -Wall -Wextra -Werror)
target_link_libraries(tdtjni PRIVATE log dl)
