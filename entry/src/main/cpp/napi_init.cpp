#include "napi/native_api.h"
#include "include/fungame_core.h"

#include <cstdint>
#include <string>
#include <vector>

static std::string ReadStringArg(napi_env env, napi_value value) {
  size_t len = 0;
  napi_get_value_string_utf8(env, value, nullptr, 0, &len);
  std::string out(len, '\0');
  if (len > 0) {
    napi_get_value_string_utf8(env, value, out.data(), len + 1, &len);
  }
  return out;
}

static napi_value ReturnNativeJson(napi_env env, uint8_t* ptr, size_t len) {
  napi_value result = nullptr;
  if (ptr != nullptr && len > 0) {
    napi_create_string_utf8(env, reinterpret_cast<const char*>(ptr), len, &result);
    fg_free(ptr, len);
  } else {
    napi_create_string_utf8(env, "{\"err\":\"empty native response\"}", NAPI_AUTO_LENGTH, &result);
  }
  return result;
}

static napi_value SupportedGames(napi_env env, napi_callback_info) {
  uint8_t* out_ptr = nullptr;
  size_t out_len = 0;
  fg_native_supported_games(&out_ptr, &out_len);
  return ReturnNativeJson(env, out_ptr, out_len);
}

static napi_value SessionCreate(napi_env env, napi_callback_info info) {
  size_t argc = 2;
  napi_value argv[2];
  napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
  uint32_t game_id = 0;
  napi_get_value_uint32(env, argv[0], &game_id);
  std::string level_json = ReadStringArg(env, argv[1]);

  uint8_t* out_ptr = nullptr;
  size_t out_len = 0;
  fg_native_session_create(
      game_id,
      reinterpret_cast<const uint8_t*>(level_json.data()),
      level_json.size(),
      &out_ptr,
      &out_len);
  return ReturnNativeJson(env, out_ptr, out_len);
}

static napi_value SessionDispatch(napi_env env, napi_callback_info info) {
  size_t argc = 2;
  napi_value argv[2];
  napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
  uint32_t handle = 0;
  napi_get_value_uint32(env, argv[0], &handle);
  std::string action_json = ReadStringArg(env, argv[1]);

  uint8_t* out_ptr = nullptr;
  size_t out_len = 0;
  fg_native_session_dispatch(
      handle,
      reinterpret_cast<const uint8_t*>(action_json.data()),
      action_json.size(),
      &out_ptr,
      &out_len);
  return ReturnNativeJson(env, out_ptr, out_len);
}

static napi_value SessionSnapshot(napi_env env, napi_callback_info info) {
  size_t argc = 1;
  napi_value argv[1];
  napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
  uint32_t handle = 0;
  napi_get_value_uint32(env, argv[0], &handle);

  uint8_t* out_ptr = nullptr;
  size_t out_len = 0;
  fg_native_session_snapshot(handle, &out_ptr, &out_len);
  return ReturnNativeJson(env, out_ptr, out_len);
}

static napi_value SessionFinalize(napi_env env, napi_callback_info info) {
  size_t argc = 2;
  napi_value argv[2];
  napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
  uint32_t handle = 0;
  napi_get_value_uint32(env, argv[0], &handle);
  std::string ctx_json = ReadStringArg(env, argv[1]);

  uint8_t* out_ptr = nullptr;
  size_t out_len = 0;
  fg_native_session_finalize(
      handle,
      reinterpret_cast<const uint8_t*>(ctx_json.data()),
      ctx_json.size(),
      &out_ptr,
      &out_len);
  return ReturnNativeJson(env, out_ptr, out_len);
}

static napi_value SessionDestroy(napi_env env, napi_callback_info info) {
  size_t argc = 1;
  napi_value argv[1];
  napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
  uint32_t handle = 0;
  napi_get_value_uint32(env, argv[0], &handle);
  fg_session_destroy(handle);
  return nullptr;
}

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
  napi_property_descriptor desc[] = {
      {"supportedGames", nullptr, SupportedGames, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"sessionCreate", nullptr, SessionCreate, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"sessionDispatch", nullptr, SessionDispatch, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"sessionSnapshot", nullptr, SessionSnapshot, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"sessionFinalize", nullptr, SessionFinalize, nullptr, nullptr, nullptr, napi_default, nullptr},
      {"sessionDestroy", nullptr, SessionDestroy, nullptr, nullptr, nullptr, napi_default, nullptr},
  };
  napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
  return exports;
}
EXTERN_C_END

static napi_module fungameModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "fungame_napi",
    .nm_priv = nullptr,
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterFungameNapiModule(void) {
  napi_module_register(&fungameModule);
}
