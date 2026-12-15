local GraphicsTrackUtil = {}

function GraphicsTrackUtil.ReportInitialConfig(mapping_level, platform, fg_mode)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.device_perf_level = mapping_level or -1
  event_data.storage_disk_type = GraphicsTrackUtil.GetStorageDiskType(platform)
  if "Win64" == platform and nil ~= fg_mode then
    event_data.graphics_hardware_fg = fg_mode - 1
  end
  GraphicsTrackUtil.FillOptions(event_data)
  _SP.Logger.LogFormat("[GraphicsInitialConfig] summary: device_perf_level=%s disk=%s fg=%s not_valid=%s not_enabled=%s", tostring(event_data.device_perf_level), tostring(event_data.storage_disk_type), tostring(event_data.graphics_hardware_fg), tostring(event_data.graphics_opt_not_valid), tostring(event_data.graphics_opt_not_enabled))
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Initial_Config, config.SubCategoryType.Initial_Config, event_data)
end

function GraphicsTrackUtil.GetStorageDiskType(platform)
  if "IOS" == platform or "Android" == platform then
    return 2
  end
  local lib = UE.USPFunctionLibrary
  if nil == lib or nil == lib.GetGameDriveType then
    return 0
  end
  local drive_type = lib.GetGameDriveType()
  if "HDD" == drive_type then
    return 1
  end
  if "SSD" == drive_type or "NVMe" == drive_type then
    return 2
  end
  return 0
end

function GraphicsTrackUtil.FillOptions(event_data)
  local gs = _SP.GameSettingSystem
  local config_table = gs._settingConfigTable
  local option_info = gs._optionInfo
  if nil == config_table then
    _SP.Logger.LogWarn("[GraphicsInitialConfig] _settingConfigTable is nil, \231\148\187\232\180\168\233\128\137\233\161\185\230\156\170\228\184\138\230\138\165")
    return
  end
  if nil == option_info then
    _SP.Logger.LogWarn("[GraphicsInitialConfig] _optionInfo is nil, \229\143\175\232\167\129\230\128\167\230\156\170\229\176\177\231\187\170")
  end
  local enum = _SP.DataManager.DataEnumTypeConfig
  local ids = {}
  for id, cfg in pairs(config_table) do
    if cfg.SubType == enum.ESubSystemType.Graphics then
      ids[#ids + 1] = id
    end
  end
  table.sort(ids)
  local not_valid, not_enabled = {}, {}
  for _, id in ipairs(ids) do
    local opt = option_info and option_info[id]
    if nil ~= opt and 0 ~= opt.bValid then
      local value = gs:GetSettingValue(id)
      if nil ~= value then
        local key = string.format("graphics_opt_%d", id)
        if gs:GetSettingType(id) == enum.ESettingType.Float then
          event_data[key] = string.format("%.3f", value)
        else
          event_data[key] = string.format("%d", value)
        end
      end
      if 0 == opt.bEnable then
        not_enabled[#not_enabled + 1] = string.format("%d", id)
      end
    else
      not_valid[#not_valid + 1] = string.format("%d", id)
    end
  end
  event_data.graphics_opt_not_valid = #not_valid > 0 and table.concat(not_valid, ",") or "empty"
  event_data.graphics_opt_not_enabled = #not_enabled > 0 and table.concat(not_enabled, ",") or "empty"
end

return GraphicsTrackUtil
