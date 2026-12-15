local GraphicsRayTracingUtil = {}
local GConst = require("Global/GlobalSystem/GameSettingSystem/GraphicsSettingConst")

function GraphicsRayTracingUtil.Evaluate(platform)
  if platform ~= GConst.RT_PLATFORM then
    return false
  end
  local lib = UE.USPFunctionLibrary
  if nil == lib or nil == lib.GetGpuVendor or nil == lib.GetGpuVideoMemoryMB or nil == lib.IsHardwareRayTracingAllowed or nil == lib.GetGpuCoreCountValue or nil == lib.GetGpuMaxCoreClockMHz then
    return false
  end
  local vendor = lib.GetGpuVendor()
  if vendor ~= GConst.RT_VENDOR then
    return false
  end
  local vram_mb = lib.GetGpuVideoMemoryMB()
  if type(vram_mb) ~= "number" or vram_mb < GConst.RT_MIN_VRAM_MB then
    return false
  end
  if lib.IsHardwareRayTracingAllowed() ~= true then
    return false
  end
  local core_count = lib.GetGpuCoreCountValue()
  local clock_mhz = lib.GetGpuMaxCoreClockMHz()
  if type(core_count) ~= "number" or core_count <= 0 or type(clock_mhz) ~= "number" or clock_mhz <= 0 then
    return false
  end
  local perf = core_count / GConst.RT_PERF_DIVISOR * clock_mhz
  if perf < GConst.RT_PERF_THRESHOLD then
    return false
  end
  _SP.Logger.LogFormat("[RTPredict] \229\133\156\229\186\149\230\161\163\228\189\141\232\161\140\229\136\164\229\174\154\228\184\186\229\143\175\229\188\128\229\133\137\232\191\189 vendor=%s vramMB=%d cores=%d clockMHz=%d perf=%.0f (\233\151\168\230\167\155 %d)", tostring(vendor), vram_mb, core_count, clock_mhz, perf, GConst.RT_PERF_THRESHOLD)
  return true
end

return GraphicsRayTracingUtil
