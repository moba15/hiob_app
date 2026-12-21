#!/usr/bin/env bash
set -euo pipefail

CMAKE_FILE="${1:-linux/CMakeLists.txt}"

if [ ! -f "$CMAKE_FILE" ]; then
  echo "Error: $CMAKE_FILE not found" >&2
  exit 1
fi

if ! grep -q "HIOB_WPE_HAS_DISABLE_ANIMATIONS" "$CMAKE_FILE"; then
  tmp_file="$(mktemp)"
  awk '
    { print }
    $0 == "include(flutter/generated_plugins.cmake)" {
      print ""
      print "# WPE WebKit 2.54+ replaced WPE_SETTING_DISABLE_ANIMATIONS with"
      print "# WPE_SETTING_REDUCED_MOTION (both boolean settings). Provide a compile-time"
      print "# compatibility alias for flutter_inappwebview_linux when building against"
      print "# newer WPE WebKit headers."
      print "if(TARGET flutter_inappwebview_linux_plugin)"
      print "  pkg_check_modules(HIOB_WPE_PLATFORM QUIET wpe-platform-2.0)"
      print "  if(HIOB_WPE_PLATFORM_FOUND)"
      print "    include(CheckCXXSourceCompiles)"
      print "    set(CMAKE_REQUIRED_INCLUDES ${HIOB_WPE_PLATFORM_INCLUDE_DIRS})"
      print "    check_cxx_source_compiles(\""
      print "      #include <wpe/wpe-platform.h>"
      print "      int main() {"
      print "        const char* s = WPE_SETTING_DISABLE_ANIMATIONS;"
      print "        (void)s;"
      print "        return 0;"
      print "      }"
      print "    \" HIOB_WPE_HAS_DISABLE_ANIMATIONS)"
      print "    if(NOT HIOB_WPE_HAS_DISABLE_ANIMATIONS)"
      print "      check_cxx_source_compiles(\""
      print "        #include <wpe/wpe-platform.h>"
      print "        int main() {"
      print "          const char* s = WPE_SETTING_REDUCED_MOTION;"
      print "          (void)s;"
      print "          return 0;"
      print "        }"
      print "      \" HIOB_WPE_HAS_REDUCED_MOTION)"
      print "      if(HIOB_WPE_HAS_REDUCED_MOTION)"
      print "        target_compile_definitions(flutter_inappwebview_linux_plugin PRIVATE"
      print "          WPE_SETTING_DISABLE_ANIMATIONS=WPE_SETTING_REDUCED_MOTION"
      print "        )"
      print "      endif()"
      print "    endif()"
      print "    unset(CMAKE_REQUIRED_INCLUDES)"
      print "  endif()"
      print "endif()"
    }
  ' "$CMAKE_FILE" > "$tmp_file"
  mv "$tmp_file" "$CMAKE_FILE"
fi

if ! grep -q "create_wpe_lib_symlinks" "$CMAKE_FILE"; then
  tmp_file="$(mktemp)"
  awk '
    { print }
    $0 == "endforeach(bundled_library)" {
      print ""
      print "# === WPE Library Symlink Creation ==="
      print "# Create the necessary soname symlinks so bundled WPE WebKit libraries can find"
      print "# each other at runtime without relying on system-installed symlinks."
      print "install(CODE \""
      print "  set(LIB_DIR \\\"${INSTALL_BUNDLE_LIB_DIR}\\\")"
      print ""
      print "  macro(create_wpe_lib_symlinks LIB_PATTERN SONAME_BASE)"
      print "    file(GLOB LIB_FILES \\\"\\${LIB_DIR}/\\${LIB_PATTERN}\\\")"
      print "    if(LIB_FILES)"
      print "      list(GET LIB_FILES 0 REAL_LIB)"
      print "      get_filename_component(REAL_LIB_NAME \\\"\\${REAL_LIB}\\\" NAME)"
      print "      string(REGEX MATCH \\\"\\\\\\\\.so\\\\\\\\.[0-9]+\\\" SOVERSION_SUFFIX \\\"\\${REAL_LIB_NAME}\\\")"
      print "      if(SOVERSION_SUFFIX)"
      print "        set(SONAME_NAME \\\"\\${SONAME_BASE}\\${SOVERSION_SUFFIX}\\\")"
      print "        set(SONAME_LINK \\\"\\${LIB_DIR}/\\${SONAME_NAME}\\\")"
      print "        if(NOT EXISTS \\\"\\${SONAME_LINK}\\\")"
      print "          execute_process(COMMAND \\${CMAKE_COMMAND} -E create_symlink"
      print "            \\\"\\${REAL_LIB_NAME}\\\" \\\"\\${SONAME_LINK}\\\")"
      print "          message(STATUS \\\"Created symlink: \\${SONAME_LINK} -> \\${REAL_LIB_NAME}\\\")"
      print "        endif()"
      print ""
      print "        set(SO_LINK \\\"\\${LIB_DIR}/\\${SONAME_BASE}.so\\\")"
      print "        if(NOT EXISTS \\\"\\${SO_LINK}\\\")"
      print "          execute_process(COMMAND \\${CMAKE_COMMAND} -E create_symlink"
      print "            \\\"\\${SONAME_NAME}\\\" \\\"\\${SO_LINK}\\\")"
      print "          message(STATUS \\\"Created symlink: \\${SO_LINK} -> \\${SONAME_NAME}\\\")"
      print "        endif()"
      print "      endif()"
      print "    endif()"
      print "  endmacro()"
      print ""
      print "  create_wpe_lib_symlinks(\\\"libWPEWebKit-2.0.so.*.*\\\" \\\"libWPEWebKit-2.0\\\")"
      print "  create_wpe_lib_symlinks(\\\"libwpe-1.0.so.*.*\\\" \\\"libwpe-1.0\\\")"
      print "  create_wpe_lib_symlinks(\\\"libWPEBackend-fdo-1.0.so.*.*\\\" \\\"libWPEBackend-fdo-1.0\\\")"
      print ""
      print "  file(GLOB FDO_SONAME_FILES \\\"\\${LIB_DIR}/libWPEBackend-fdo-1.0.so.[0-9]\\\")"
      print "  if(FDO_SONAME_FILES)"
      print "    list(GET FDO_SONAME_FILES 0 FDO_SONAME_FILE)"
      print "    get_filename_component(FDO_SONAME_NAME \\\"\\${FDO_SONAME_FILE}\\\" NAME)"
      print "    set(DEFAULT_BACKEND_LINK \\\"\\${LIB_DIR}/libWPEBackend-default.so\\\")"
      print "    if(NOT EXISTS \\\"\\${DEFAULT_BACKEND_LINK}\\\")"
      print "      execute_process(COMMAND \\${CMAKE_COMMAND} -E create_symlink"
      print "        \\\"\\${FDO_SONAME_NAME}\\\" \\\"\\${DEFAULT_BACKEND_LINK}\\\")"
      print "      message(STATUS \\\"Created symlink: \\${DEFAULT_BACKEND_LINK} -> \\${FDO_SONAME_NAME}\\\")"
      print "    endif()"
      print "  endif()"
      print "\" COMPONENT Runtime)"
    }
  ' "$CMAKE_FILE" > "$tmp_file"
  mv "$tmp_file" "$CMAKE_FILE"
fi
