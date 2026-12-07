cmake_minimum_required(VERSION 3.16)
project(fungame_napi)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})
include_directories(${NATIVERENDER_ROOT_PATH}/include)

add_library(fungame_napi SHARED napi_init.cpp)

# Link prebuilt Rust core shared library (`libfungame_core.so`) synced from @farfarfun/fungame-game-core
set(FUNGAME_CORE_SO ${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/libfungame_core.so)
if(EXISTS ${FUNGAME_CORE_SO})
    add_library(fungame_core SHARED IMPORTED)
    set_target_properties(fungame_core PROPERTIES IMPORTED_LOCATION ${FUNGAME_CORE_SO})
    target_link_libraries(fungame_napi PUBLIC libace_napi.z.so fungame_core)
else()
    target_link_libraries(fungame_napi PUBLIC libace_napi.z.so)
endif()
