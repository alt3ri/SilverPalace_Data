local GraphicsSettingSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local GConst = require("Global/GlobalSystem/GameSettingSystem/GraphicsSettingConst")
local GraphicsRayTracingUtil = require("Global/GlobalSystem/GameSettingSystem/GraphicsRayTracingUtil")
local GraphicsHTTPDeviceUtil = require("Global/GlobalSystem/GameSettingSystem/GraphicsHTTPDeviceUtil")
local GraphicsTrackUtil = require("Global/GlobalSystem/GameSettingSystem/GraphicsTrackUtil")
local GraphicsEnum = _SP.DataManager.DataEnumTypeConfig.ESettingID
local json = require("Util/Json/dkjson")
local SceneDetailDefaultDeviceID = {
  Win64 = -1,
  IOS = GConst.DEFAULT_IOS_DEVICE_ID,
  Android = GConst.DEFAULT_ANDROID_DEVICE_ID
}
local UNREADY_REPORT_MAX = 5
local PredictedRowIDs = {}
for _, row_id in pairs(GConst.GPU_TIER_ROW_ID) do
  PredictedRowIDs[row_id] = true
end

function GraphicsSettingSystem:OnInitialize()
  self.profileName = "g_GraphicsSettingSystem"
  self.AAMode = GConst.SS_TSR
  self.previous_AA_Mode = nil
  self.GraphicsSettingTable = nil
  self._GraphicsSettingTableInited = false
  self.SceneDetailSettingTable = nil
  self._SceneDetailSettingTableInited = false
  self.FeatureIDs = {}
  self.AdvanceFeatureIds = {}
  self.CustomFeatureIds = {}
  self.LinkageTriggerLookup = {}
  self._FeatureInfoInited = false
  self.OptionMappingLookup = {}
  self.DeviceOptionDefaultsLookup = {}
  self.PadMappingLookup = {}
  self._PadMappingCache = {}
  self._OptionMappingValidated = false
  self._OptionMappingInited = false
  self.LoadFeatureLookup = {}
  self.LoadLevelLookup = {}
  self.LinkageSourceLookup = {}
  self._sessionRTActive = false
  self.EnterMapCvarCommands = {}
  self.ExitMapCvarCommands = {}
  self._LevelSwitchCvarInited = false
  self._GCLevelsCache = {}
  self.GCLevelsCacheInitialized = false
  self.GPUSupportRT = false
  self.LevelSettingFeatureIds = {}
  self._LevelSettingFeatureIdsInited = false
  self._FGRateSupport = {}
  self._fgRateWasRunning = false
  self.ResolutionsInfo = {}
  self._onCurrentResolutionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._onEquipmentLoadChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._AAModeRules = {
    [GConst.SS_DLSS] = {
      SR = {
        visibleFunc = function()
          return self:IsDLSSSRSupported()
        end,
        locked = false
      }
    },
    [GConst.SS_FSR] = {
      SR = {
        visibleFunc = function()
          return self:IsFSRSRSupported()
        end,
        locked = false
      }
    },
    [GConst.SS_XESS] = {
      SR = {
        visibleFunc = function()
          return self:IsXeSSSRSupported()
        end,
        locked = false
      }
    },
    [GConst.SS_TSR] = {
      SR = {
        visibleFunc = function()
          return true
        end,
        locked = false
      }
    }
  }
  self.previous_vsync_mode = 1
  self._pendingAAModeSwitch = nil
  self.PreGraphicsQuality = nil
  self._presetBeforeCustom = nil
  self.EnableBrightnessSetting = false
  self.DisableSetting = false
  self.LoadDebugEnabled = false
  self._initialConfigReported = false
  self.bPreviewPlatformActive = UE.USPSystemFunctionLibrary.IsFeatureLevelPreviewActive()
  self.bPCDeviceProfilePreviewActive = UE.USPSystemFunctionLibrary.IsPCDeviceProfilePreviewActive()
  self.PreviewPlatformName = UE.USPSystemFunctionLibrary.GetPreviewPlatformNameString()
  _SP.Logger.LogFormat("[GraphicsSettingSystem:OnInitialize] PreviewPlatform: active=%s, pcDeviceProfile=%s, name=%s", tostring(self.bPreviewPlatformActive), tostring(self.bPCDeviceProfilePreviewActive), self.PreviewPlatformName)
  self:LoadDataTable()
  self:InitDefaultTextureQuality()
  self.SavedGraphicsSetting = self:GetAllSavedGraphicsSettings()
  self.AAModePrefs = self.SavedGraphicsSetting.AAModePrefs
  self._presetBeforeCustom = self.SavedGraphicsSetting.PresetBeforeCustom
  self._savedDirty = false
  self.bHasHotupdated = false
  self:_InitSessionLoadedFGMode()
  self:_InitFGRateSupportCache()
  self:_InitSessionRayTracingState()
  self.AfterTravelMainLevelCvarCommands = {}
  _SP.Logger.Log(string.format("GraphicsSettingSystem:OnInitialize over: DLSS_SR=%s FSR_SR=%s DLSS_FG=%s FSR_FG=%s XeSS_FG=%s", tostring(self:IsDLSSSRSupported()), tostring(self:IsFSRSRSupported()), tostring(self:IsDLSSFGSupported()), tostring(self:IsFSRFGSupported()), tostring(self:IsXeSSFGSupported())))
end

function GraphicsSettingSystem:OnPostInitialize()
  self.DelegateHandle_CalOption = _SP.GameSettingSystem:RegisterGameSettingCalOptionDelegate(self, self.CalOption)
  self.DelegateHandle_SettingChanged = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self.CacheVersion = _SP.GameSettingSystem:GetSettingSubVersion(_SP.DataManager.DataEnumTypeConfig.ESubSystemType.Graphics)
  self.DelegateHandle_VersionUpdateFinished = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.HotReloadDataTable)
  self.DelegateHandle_MainLevelStateChange = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self._bSettingReplayDone = false
  self._lastLoadState = nil
  self._deferredByPopup = false
  self:UpdateCrashGraphicsSettingInfo()
end

function GraphicsSettingSystem:OnUnInitialize()
  self.DefaultTextureQuality = nil
  self.DefaultDeviceID = nil
  self._CachedDeviceSetting = nil
  self._CachedDeviceSettingInitialized = false
  self._DeviceInfoReadyForMatch = nil
  self._UnreadyFallbackReportCount = nil
  self._NoCpuStringReportCount = nil
  self._CachedSceneDetailSetting = nil
  self._MobilePerfTierCache = {}
  self.EnableBrightnessSetting = false
  self.DisableSetting = false
  self.PreGraphicsQuality = nil
  self._presetBeforeCustom = nil
  self.ResolutionsInfo = {}
  self.AAModePrefs = nil
  self.GraphicsSettingTable = nil
  self._GraphicsSettingTableInited = false
  self.SceneDetailSettingTable = nil
  self._SceneDetailSettingTableInited = false
  self.FeatureIDs = {}
  self.AdvanceFeatureIds = {}
  self.CustomFeatureIds = {}
  self.LinkageTriggerLookup = {}
  self._FeatureInfoInited = false
  self.OptionMappingLookup = {}
  self.DeviceOptionDefaultsLookup = {}
  self.PadMappingLookup = {}
  self._PadMappingCache = {}
  self._OptionMappingValidated = false
  self._OptionMappingInited = false
  self.LoadFeatureLookup = {}
  self.LoadLevelLookup = {}
  self.LinkageSourceLookup = {}
  self._sessionRTActive = false
  self._initialConfigReported = nil
  self._bSettingReplayDone = false
  self._lastLoadState = nil
  self._deferredByPopup = false
  self._PadState = false
  self._PadStateResolved = false
  self.EnterMapCvarCommands = {}
  self.ExitMapCvarCommands = {}
  self._LevelSwitchCvarInited = false
  self._GCLevelsCache = {}
  self.GCLevelsCacheInitialized = false
  self.GPUSupportRT = false
  self.LevelSettingFeatureIds = {}
  self._LevelSettingFeatureIdsInited = false
  self._FGRateSupport = {}
  self._fgRateWasRunning = false
  if self._onCurrentResolutionChangedDelegate then
    self._onCurrentResolutionChangedDelegate:RemoveAll()
    self._onCurrentResolutionChangedDelegate = nil
  end
  if self._onEquipmentLoadChangedDelegate then
    self._onEquipmentLoadChangedDelegate:RemoveAll()
    self._onEquipmentLoadChangedDelegate = nil
  end
  if self.DelegateHandle_CalOption then
    _SP.GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(self.DelegateHandle_CalOption)
    self.DelegateHandle_CalOption = nil
  end
  if self.DelegateHandle_SettingChanged then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.DelegateHandle_SettingChanged)
    self.DelegateHandle_SettingChanged = nil
  end
  if self.DelegateHandle_MainLevelStateChange and -1 ~= self.DelegateHandle_MainLevelStateChange then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.DelegateHandle_MainLevelStateChange)
    self.DelegateHandle_MainLevelStateChange = nil
  end
  if self.DelegateHandle_VersionUpdateFinished then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.DelegateHandle_VersionUpdateFinished)
    self.DelegateHandle_VersionUpdateFinished = nil
  end
  _SP.Logger.Log("GraphicsSettingSystem:OnUnInitialize over")
end

function GraphicsSettingSystem:UpdateCrashGraphicsSettingInfo()
  if not _SP.GameSettingSystem:HasInitialized() then
    return
  end
  local graphics_info = self:SettingDebugPrint_EN()
  if nil ~= graphics_info and "" ~= graphics_info then
    UE.ULogVerbosityExt.Get():SetGraphicsQualityInfo(graphics_info)
  end
end

function GraphicsSettingSystem:RegisterCurrentResolutionChangedDelegate(luaobject, callback, ...)
  return self._onCurrentResolutionChangedDelegate:Register(luaobject, callback, ...)
end

function GraphicsSettingSystem:UnRegisterCurrentResolutionChangedDelegate(BindID)
  if self._onCurrentResolutionChangedDelegate then
    self._onCurrentResolutionChangedDelegate:UnRegister(BindID)
  end
end

function GraphicsSettingSystem:RegisterEquipmentLoadChangedDelegate(luaobject, callback, ...)
  return self._onEquipmentLoadChangedDelegate:Register(luaobject, callback, ...)
end

function GraphicsSettingSystem:UnRegisterEquipmentLoadChangedDelegate(BindID)
  if self._onEquipmentLoadChangedDelegate then
    self._onEquipmentLoadChangedDelegate:UnRegister(BindID)
  end
end

function GraphicsSettingSystem:_GetEffectivePlatform()
  local plat = _SP.GEnv.Platform
  if "Editor" == plat then
    if self.bPreviewPlatformActive then
      local pn = self.PreviewPlatformName
      if string.sub(pn, 1, 7) == "Android" then
        return "Android"
      elseif string.sub(pn, 1, 3) == "IOS" then
        return "IOS"
      end
    end
    return "Win64"
  end
  return plat
end

function GraphicsSettingSystem:_IsMobilePlatform()
  local plat = self:_GetEffectivePlatform()
  return "IOS" == plat or "Android" == plat
end

function GraphicsSettingSystem:InitDefaultTextureQuality()
  local plat = self:_GetEffectivePlatform()
  self.DefaultTextureQuality = GConst.DEFAULT_PC_TEXTURE_QUALITY
  self.DefaultDeviceID = GConst.DEFAULT_PC_DEVICE_ID
  if "PS5" == plat then
    self.DefaultDeviceID = GConst.DEFAULT_PS5_DEVICE_ID
    self.DefaultTextureQuality = 151
  end
end

function GraphicsSettingSystem:SaveCustomGraphicsQuality()
  local saved = self.SavedGraphicsSetting
  local tem_data = {
    GraphicsQuality = saved.GraphicsQuality or GConst.QUALITY_HIGHEST,
    SuperResolutionQuality = saved.SuperResolutionQuality or GConst.DEFAULT_FALLBACK_QUALITY,
    FGMode = saved.FGMode or GConst.FG_OFF,
    VSyncOn = saved.VSyncOn,
    AAModePrefs = saved.AAModePrefs,
    WindowedResolution = saved.WindowedResolution,
    FullScreenResolution = saved.FullScreenResolution,
    RayTracingEnabled = saved.RayTracingEnabled or false,
    RayTracingCVarApplied = saved.RayTracingCVarApplied or false,
    RayTracingPopupShown = saved.RayTracingPopupShown or false,
    FrameGenerationPopupShown = saved.FrameGenerationPopupShown or false,
    PresetBeforeCustom = saved.PresetBeforeCustom,
    FrameRateBeforeFG = saved.FrameRateBeforeFG,
    VSyncBeforeFG = saved.VSyncBeforeFG
  }
  local data = json.encode(tem_data, {indent = true})
  _SP.LoadManager:SaveStringToFile("LocalCache/GraphicsQuality.json", data, _SP.PathUtil.DirectoryType.Saved)
end

function GraphicsSettingSystem:ResetRayTracingCVarApplied()
  if self.SavedGraphicsSetting then
    self.SavedGraphicsSetting.RayTracingCVarApplied = false
  end
end

function GraphicsSettingSystem:ResetGraphicsPopupShown()
  if self.SavedGraphicsSetting then
    self.SavedGraphicsSetting.RayTracingPopupShown = false
    self.SavedGraphicsSetting.FrameGenerationPopupShown = false
  end
end

function GraphicsSettingSystem:_MarkSavedDirty()
  self._savedDirty = true
end

function GraphicsSettingSystem:FlushIfDirty()
  if self._savedDirty then
    self:SaveCustomGraphicsQuality()
    self._savedDirty = false
  end
end

function GraphicsSettingSystem:_GetFeatureInfoTableType()
  local plat = self:_GetEffectivePlatform()
  if "Win64" == plat or "PS5" == plat then
    return _SP.DataManager.DBConfig.TableType.C_GraphicsFeatureInfo_PC
  else
    return _SP.DataManager.DBConfig.TableType.C_GraphicsFeatureInfo_Mobile
  end
end

function GraphicsSettingSystem:_IsDataReady()
  local dm = _SP.DataManager
  local DBConfig = dm.DBConfig.TableType
  
  local function isLoaded(tableType)
    return dm.DataTableMap[tableType] ~= nil or nil ~= dm.ConstDataTableMap[tableType]
  end
  
  local scene_detail_ready = self:_IsMobilePlatform() or isLoaded(DBConfig.C_SceneDetailSetting)
  return isLoaded(DBConfig.C_GraphicsSetting) and isLoaded(DBConfig.C_GraphicsLevelSetting) and isLoaded(DBConfig.C_GraphicsOptionMapping) and isLoaded(DBConfig.C_LevelSwitchCVar) and isLoaded(self:_GetFeatureInfoTableType()) and scene_detail_ready
end

function GraphicsSettingSystem:_EnsureDataReady()
  if not self:_IsDataReady() then
    local dm = _SP.DataManager
    local DBConfig = dm.DBConfig.TableType
    dm:GetTable(DBConfig.C_GraphicsSetting)
    dm:GetTable(self:_GetFeatureInfoTableType())
    dm:GetTable(DBConfig.C_LevelSwitchCVar)
    dm:GetTable(DBConfig.C_GraphicsOptionMapping)
    dm:GetTable(DBConfig.C_GraphicsLevelSetting)
    if not self:_IsMobilePlatform() then
      dm:GetTable(DBConfig.C_SceneDetailSetting)
    end
  end
  if not self._GraphicsSettingTableInited then
    self:OnGraphicsSettingLoaded()
  end
  if not self._FeatureInfoInited then
    self:OnFeatureInfoLoaded()
  end
  if not self._LevelSwitchCvarInited then
    self:InitLevelSwitchCvarData()
  end
  if not self._OptionMappingInited then
    self:OnOptionMappingLoaded()
  end
  if not self.GCLevelsCacheInitialized then
    self:OnGraphicsLevelSettingLoaded()
  end
  if not self:_IsMobilePlatform() and not self._SceneDetailSettingTableInited then
    self:OnSceneDetailSettingLoaded()
  end
end

function GraphicsSettingSystem:LoadDataTable()
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_GraphicsSetting, self, self.OnGraphicsSettingLoaded)
  _SP.DataManager:LoadTable(self:_GetFeatureInfoTableType(), self, self.OnFeatureInfoLoaded)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_LevelSwitchCVar, self, self.InitLevelSwitchCvarData)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_GraphicsOptionMapping, self, self.OnOptionMappingLoaded)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_GraphicsLevelSetting, self, self.OnGraphicsLevelSettingLoaded)
  if not self:_IsMobilePlatform() then
    _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_SceneDetailSetting, self, self.OnSceneDetailSettingLoaded)
  end
end

function GraphicsSettingSystem:HotReloadDataTable()
  self.GraphicsSettingTable = nil
  self._GraphicsSettingTableInited = false
  self.SceneDetailSettingTable = nil
  self._SceneDetailSettingTableInited = false
  self.FeatureIDs = {}
  self.AdvanceFeatureIds = {}
  self.CustomFeatureIds = {}
  self.LinkageTriggerLookup = {}
  self._FeatureInfoInited = false
  self.OptionMappingLookup = {}
  self.DeviceOptionDefaultsLookup = {}
  self.PadMappingLookup = {}
  self._PadMappingCache = {}
  self._OptionMappingValidated = false
  self._OptionMappingInited = false
  self.LoadFeatureLookup = {}
  self.LoadLevelLookup = {}
  self.LinkageSourceLookup = {}
  self.EnterMapCvarCommands = {}
  self.ExitMapCvarCommands = {}
  self._LevelSwitchCvarInited = false
  self._GCLevelsCache = {}
  self.GCLevelsCacheInitialized = false
  self.GPUSupportRT = false
  self.LevelSettingFeatureIds = {}
  self._LevelSettingFeatureIdsInited = false
  self:LoadDataTable()
  self:_EnsureDataReady()
  self.bHasHotupdated = true
  local fg_mode = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGeneration)
  if nil == fg_mode then
    fg_mode = self.SavedGraphicsSetting and self.SavedGraphicsSetting.FGMode or GConst.FG_OFF
  end
  self:_ApplyFrameGenerationCVar(fg_mode)
  self:UpdateCrashGraphicsSettingInfo()
  _SP.GameSettingSystem:UpdateOption()
end

function GraphicsSettingSystem:OnGraphicsSettingLoaded()
  if not self._GraphicsSettingTableInited then
    local base = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicsSetting)
    self.GraphicsSettingTable = GraphicsHTTPDeviceUtil.Apply(base)
    self._CachedDeviceSetting = nil
    self._GraphicsSettingTableInited = true
  end
  if self:_IsDataReady() then
    self:_BuildGCLevelsCache()
  end
end

function GraphicsSettingSystem:OnGraphicsLevelSettingLoaded()
  if not self._LevelSettingFeatureIdsInited then
    self.LevelSettingFeatureIds = {}
    local level_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicsLevelSetting)
    if nil ~= level_table then
      for _, row in pairs(level_table) do
        local info = row.FeatureInfo
        if type(info) == "string" then
          info = {info}
        end
        if type(info) == "table" then
          for _, v in pairs(info) do
            local fid = tonumber(string.match(tostring(v), "^(%d+):"))
            if nil ~= fid then
              self.LevelSettingFeatureIds[fid] = true
            end
          end
        end
      end
    end
    self._LevelSettingFeatureIdsInited = true
  end
  if self:_IsDataReady() then
    self:_BuildGCLevelsCache()
  end
end

function GraphicsSettingSystem:OnSceneDetailSettingLoaded()
  if not self._SceneDetailSettingTableInited then
    self.SceneDetailSettingTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SceneDetailSetting)
    self._CachedSceneDetailSetting = nil
    self._SceneDetailSettingTableInited = true
  end
end

function GraphicsSettingSystem:OnFeatureInfoLoaded()
  if not self._FeatureInfoInited then
    self.FeatureIDs = {}
    local feature_info_table = _SP.DataManager:GetTable(self:_GetFeatureInfoTableType())
    if nil ~= feature_info_table then
      local current_plat = self:_GetEffectivePlatform()
      for k, v in pairs(feature_info_table) do
        local platforms = v.Platforms
        if nil == platforms or "" == platforms then
          self.FeatureIDs[k] = v
        elseif type(platforms) == "string" then
          if platforms == current_plat then
            self.FeatureIDs[k] = v
          end
        elseif type(platforms) == "table" then
          if 0 == #platforms then
            self.FeatureIDs[k] = v
          else
            for _, p in ipairs(platforms) do
              if p == current_plat then
                self.FeatureIDs[k] = v
                break
              end
            end
          end
        end
      end
    end
    self.AdvanceFeatureIds = {}
    self.CustomFeatureIds = {}
    self.LinkageTriggerLookup = {}
    self.LinkageSourceLookup = {}
    self.LoadFeatureLookup = {}
    for id, v in pairs(self.FeatureIDs) do
      if GConst.IsAdvanceID(id) then
        table.insert(self.AdvanceFeatureIds, id)
      end
      if GConst.IsCustomID(id) and id ~= GraphicsEnum.SceneDetails then
        table.insert(self.CustomFeatureIds, id)
      end
      local option_load = v.OptionLoad
      if type(option_load) == "number" then
        option_load = {option_load}
      end
      if type(option_load) == "table" and #option_load > 0 then
        self.LoadFeatureLookup[id] = option_load
      end
      if nil ~= v.LinkageTrigger and "" ~= v.LinkageTrigger then
        local linked = {}
        if "table" == type(v.LinkageTrigger) then
          for _, item in ipairs(v.LinkageTrigger) do
            local lid = tonumber(item)
            if nil ~= lid then
              table.insert(linked, lid)
            end
          end
        elseif "number" == type(v.LinkageTrigger) then
          table.insert(linked, v.LinkageTrigger)
        else
          local ids = _SP.SPUtil.split(tostring(v.LinkageTrigger), "#")
          if ids then
            for _, id_str in ipairs(ids) do
              local lid = tonumber(id_str)
              if nil ~= lid then
                table.insert(linked, lid)
              end
            end
          end
        end
        if #linked > 0 then
          self.LinkageTriggerLookup[id] = linked
          _SP.Logger.Log(string.format("[LinkageTrigger] Registered: %d -> {%s}", id, table.concat(linked, ",")))
        end
      end
    end
    self.LinkageSourceLookup = {}
    for src_id, targets in pairs(self.LinkageTriggerLookup) do
      for _, target_id in ipairs(targets) do
        local existing = self.LinkageSourceLookup[target_id]
        if nil ~= existing and existing ~= src_id then
          _SP.Logger.LogWarn(string.format("[LinkageTrigger] Target %d has multiple sources (%d, %d), keeping %d", target_id, existing, src_id, existing))
        else
          self.LinkageSourceLookup[target_id] = src_id
        end
      end
    end
    if not self.FeatureIDs[GraphicsEnum.SceneDetails] and _SP.GEnv.Platform ~= "PS5" then
      self.FeatureIDs[GraphicsEnum.SceneDetails] = {
        FeatureId = GraphicsEnum.SceneDetails,
        ExeOrder = 99
      }
    end
    self._FeatureInfoInited = true
  end
  if self:_IsDataReady() then
    self:_BuildGCLevelsCache()
  end
end

function GraphicsSettingSystem:OnOptionMappingLoaded()
  if not self._OptionMappingInited then
    self.OptionMappingLookup = {}
    self.PadMappingLookup = {}
    self._PadMappingCache = {}
    self.LoadLevelLookup = {}
    self._OptionMappingValidated = false
    local mapping_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicsOptionMapping)
    if nil ~= mapping_table then
      for id, row in pairs(mapping_table) do
        self.OptionMappingLookup[id] = {}
        local level_defaults = {}
        for field_name, mapping in pairs(row) do
          local setting_id_str = string.match(field_name, "^opt_(%d+)$")
          if nil ~= setting_id_str then
            self.OptionMappingLookup[id][tonumber(setting_id_str)] = mapping
          end
          local def_id_str = string.match(field_name, "^def_(%d+)$")
          if nil ~= def_id_str then
            local def_value = tonumber(mapping)
            if nil ~= def_value then
              level_defaults[tonumber(def_id_str)] = def_value
            end
          end
        end
        self.DeviceOptionDefaultsLookup[id] = level_defaults
        local pad_target = row.PadMappingID
        if type(pad_target) == "number" and pad_target > 0 then
          self.PadMappingLookup[id] = pad_target
        end
        local level_info = row.LoadLevelInfo
        if type(level_info) == "number" then
          level_info = {level_info}
        end
        self.LoadLevelLookup[id] = {
          total = tonumber(row.TotalLoadInfo),
          green_max = type(level_info) == "table" and tonumber(level_info[1]) or nil,
          yellow_max = type(level_info) == "table" and tonumber(level_info[2]) or nil
        }
      end
    end
    self._OptionMappingInited = true
  end
  if self:_IsDataReady() then
    self:_BuildGCLevelsCache()
  end
end

function GraphicsSettingSystem:InitLevelSwitchCvarData()
  if self._LevelSwitchCvarInited then
    return
  end
  self.EnterMapCvarCommands = {}
  self.ExitMapCvarCommands = {}
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LevelSwitchCVar)
  if nil == table_data then
    return
  end
  local current_plat = self:_GetEffectivePlatform()
  for _, v in pairs(table_data) do
    if nil ~= v.Scene and nil ~= v.Plat and v.Plat ~= "" and v.Plat == current_plat then
      self.EnterMapCvarCommands[v.Scene] = v.OnEnterMap or {}
      self.ExitMapCvarCommands[v.Scene] = v.OnExitMap or {}
    end
  end
  self._LevelSwitchCvarInited = true
end

function GraphicsSettingSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if ArriveState == UE.ESPGameMainLevelSwitchState.BeforeTravelToEmptyLevel then
    self:OnExitMainLevel()
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.AfterTravelMainLevel then
    self:OnEnterMainLevel()
  end
end

function GraphicsSettingSystem:OnExitMainLevel()
  local scene = _SP.SceneManager.CurrentSwitcher.LoadingInfo.CurrentMainLevel
  local cmds = self.ExitMapCvarCommands[scene]
  if nil == cmds then
    return
  end
  for _, cmd in pairs(cmds) do
    self:ProcessCVarCommand(cmd)
  end
end

function GraphicsSettingSystem:OnEnterMainLevel()
  local scene = _SP.SceneManager.CurrentSwitcher.LoadingInfo.SwitchToMainLevel
  if nil == scene then
    _SP.Logger.LogWarn("GraphicsSettingSystem:OnEnterMainLevel scene is nil")
    return
  end
  local cmds = self.EnterMapCvarCommands[scene]
  if nil == cmds then
    return
  end
  for _, cmd in pairs(cmds) do
    self:ProcessCVarCommand(cmd)
  end
end

function GraphicsSettingSystem:IsCustomFeatureID(feature_id)
  if nil == feature_id or nil == self.FeatureIDs or nil == self.FeatureIDs[feature_id] then
    return false
  end
  return GConst.IsCustomID(feature_id)
end

function GraphicsSettingSystem:IsAdvanceFeatureID(feature_id)
  if nil == feature_id or nil == self.FeatureIDs or nil == self.FeatureIDs[feature_id] then
    return false
  end
  return GConst.IsAdvanceID(feature_id)
end

function GraphicsSettingSystem:IsValidOption(option_id)
  if nil == option_id or nil == self.FeatureIDs then
    return false
  end
  return nil ~= self.FeatureIDs[option_id]
end

function GraphicsSettingSystem:_CheckCVarBool(cvar_name)
  local val = UE.USPFunctionLibrary.GetCVar_CPP(cvar_name)
  if not val then
    return false
  end
  local str = string.lower(string.gsub(tostring(val), "%s+", ""))
  return "true" == str or "1" == str
end

function GraphicsSettingSystem:IsDLSSSRSupported()
  return UE.USPFunctionLibrary.QueryDLSSSRSupport()
end

function GraphicsSettingSystem:IsDLSSFGSupported()
  return UE.USPFunctionLibrary.IsDLSSGSupported()
end

function GraphicsSettingSystem:IsFSRSupported()
  return self:_CheckCVarBool("r.FidelityFX.FSR.Supported")
end

function GraphicsSettingSystem:IsFSRSRSupported()
  return self:IsFSRSupported()
end

function GraphicsSettingSystem:IsFSRFGSupported()
  return self:IsFSRSupported()
end

function GraphicsSettingSystem:IsXeSSSRSupported()
  return self:_CheckCVarBool("r.XeSS.Supported")
end

function GraphicsSettingSystem:IsXeSSFGSupported()
  return self:_CheckCVarBool("r.XeFG.Supported")
end

function GraphicsSettingSystem:IsDLSSGModeSupported(mode)
  if nil == mode or nil == UE.USPFunctionLibrary.IsDLSSGModeSupported then
    return false
  end
  return UE.USPFunctionLibrary.IsDLSSGModeSupported(mode) == true
end

function GraphicsSettingSystem:IsXeSSFGModeSupported(mode)
  if nil == mode then
    return false
  end
  local max_interpolated_frames = tonumber(UE.USPFunctionLibrary.GetCVar_CPP("r.XeFG.MaxInterpolatedFrames")) or 0
  local interpolated_frames = mode - 1
  return interpolated_frames >= 1 and max_interpolated_frames >= interpolated_frames
end

function GraphicsSettingSystem:_InitFGRateSupportCache()
  self._FGRateSupport = {}
  if self._sessionLoadedFGMode == GConst.FG_DLSS then
    local dlss_modes = {
      [GConst.FG_RATE_DYNAMIC] = 241,
      [GConst.FG_RATE_2X] = 17,
      [GConst.FG_RATE_3X] = 23,
      [GConst.FG_RATE_4X] = 31,
      [GConst.FG_RATE_5X] = 37,
      [GConst.FG_RATE_6X] = 41
    }
    for rate, mode in pairs(dlss_modes) do
      self._FGRateSupport[rate] = self:IsDLSSGModeSupported(mode)
    end
  elseif self._sessionLoadedFGMode == GConst.FG_XESS then
    for rate = GConst.FG_RATE_2X, GConst.FG_RATE_4X do
      self._FGRateSupport[rate] = self:IsXeSSFGModeSupported(rate)
    end
  end
end

function GraphicsSettingSystem:IsSROptBlocked()
  local rule = self._AAModeRules[self.AAMode]
  if not rule then
    _SP.Logger.LogWarn("GraphicsSettingSystem: AAMode has no rule in _AAModeRules, SR treated as blocked", tostring(self.AAMode))
    return true
  end
  return rule.SR.locked
end

function GraphicsSettingSystem:_IsFrameGenerationEnabledForValue(fg_val)
  if nil == fg_val or fg_val == GConst.FG_OFF then
    _SP.Logger.Log(string.format("[FG-FrameRateLock] _IsFrameGenerationEnabledForValue: fg_val=%s (nil or FG_OFF) -> false", tostring(fg_val)))
    return false
  end
  if fg_val ~= self._sessionLoadedFGMode then
    _SP.Logger.Log(string.format("[FG-FrameRateLock] _IsFrameGenerationEnabledForValue: fg_val=%s ~= sessionLoadedFGMode=%s -> false", tostring(fg_val), tostring(self._sessionLoadedFGMode)))
    return false
  end
  local result = false
  if fg_val == GConst.FG_DLSS then
    result = self:IsDLSSFGSupported()
  elseif fg_val == GConst.FG_FSR then
    result = self:IsFSRFGSupported()
  elseif fg_val == GConst.FG_XESS then
    result = self:IsXeSSFGSupported()
  end
  _SP.Logger.Log(string.format("[FG-FrameRateLock] _IsFrameGenerationEnabledForValue: fg_val=%s, sessionLoadedFGMode=%s, hw_support=%s -> %s", tostring(fg_val), tostring(self._sessionLoadedFGMode), tostring(result), tostring(result)))
  return result
end

function GraphicsSettingSystem:IsValidFeatureOptionID(key, setting_value)
  if setting_value < GConst.FEATURE_OPT_MIN or setting_value > GConst.FEATURE_OPT_MAX or self.FeatureIDs == nil then
    return false, nil
  end
  local feature_info = self.FeatureIDs[key]
  if nil ~= feature_info then
    local fk = self:GetMappedFeatureKey(key, setting_value)
    return nil ~= feature_info[fk] and nil ~= feature_info[fk][1]
  end
  return false
end

function GraphicsSettingSystem:CanChangeGCQualityToCustom(feature_id)
  if self.FeatureIDs == nil or self.FeatureIDs[feature_id] == nil then
    return false
  end
  return self.FeatureIDs[feature_id].GCQualityToCustom or false
end

function GraphicsSettingSystem:_IsImageQualityInChangeSet()
  local changed = _SP.GameSettingSystem._changedSettingIDLookup or {}
  return changed[GraphicsEnum.ImageQuality] == true
end

function GraphicsSettingSystem:ResetPadStateForTest()
  self._PadState = false
  self._PadStateResolved = false
  _SP.Logger.Log("[PadDetect] \229\183\178\230\184\133\229\185\179\230\157\191\229\136\164\229\174\154\231\188\147\229\173\152\239\188\140\228\184\139\230\172\161 _IsPad() \229\176\134\233\135\141\230\150\176\229\136\164\229\174\154")
end

function GraphicsSettingSystem:GetDeviceMappingLevel()
  local device_setting = self:FindMatchedDeviceSetting()
  if nil == device_setting then
    return nil
  end
  local mapping_level = device_setting.MappingLevel
  return mapping_level
end

function GraphicsSettingSystem:GetDevicePerfLevel()
  if self:_GetEffectivePlatform() ~= "Win64" then
    return nil
  end
  self:_EnsureDataReady()
  local mapping_level = self:GetDeviceMappingLevel()
  if nil == mapping_level then
    return nil
  end
  return GConst.CalcPcDevicePerfLevel(mapping_level)
end

function GraphicsSettingSystem:GetMappedFeatureKey(feature_id, setting_val)
  local mapping_level = self:GetDeviceMappingLevel()
  if nil == mapping_level then
    return GConst.FeatureKey(setting_val)
  end
  local level_mappings = self.OptionMappingLookup[mapping_level]
  if nil == level_mappings then
    return GConst.FeatureKey(setting_val)
  end
  local mapping = level_mappings[feature_id]
  if nil == mapping then
    return GConst.FeatureKey(setting_val)
  end
  if setting_val < 1 or setting_val > #mapping then
    return GConst.FeatureKey(setting_val)
  end
  local mapped_index = mapping[setting_val]
  local mapped_key = "Feature" .. tostring(mapped_index)
  local feature_info = self.FeatureIDs[feature_id]
  if nil ~= feature_info and nil == feature_info[mapped_key] then
    _SP.Logger.LogWarn(string.format("GraphicsSettingSystem: Mapped Feature%d not found in FeatureInfo for feature %d (setting_val=%d)", mapped_index, feature_id, setting_val))
    return GConst.FeatureKey(setting_val)
  end
  return mapped_key
end

function GraphicsSettingSystem:GetMappedFeatureVal(feature_id, setting_val)
  local mapped_key = self:GetMappedFeatureKey(feature_id, setting_val)
  local mapped_index = tonumber(string.match(mapped_key, "Feature(%d+)"))
  if nil ~= mapped_index then
    return mapped_index + 1
  end
  return setting_val
end

function GraphicsSettingSystem:_ValidateOptionMappingLength(graphics_options)
  if self._OptionMappingValidated then
    return
  end
  self._OptionMappingValidated = true
  local mapping_level = self:GetDeviceMappingLevel()
  if nil == mapping_level then
    return
  end
  local level_mappings = self.OptionMappingLookup[mapping_level]
  if nil == level_mappings then
    return
  end
  for setting_id, mapping in pairs(level_mappings) do
    local option = graphics_options[setting_id]
    if nil ~= option and nil ~= option.Option and #mapping > #option.Option then
      _SP.Logger.LogWarn(string.format("GraphicsSettingSystem: Option mapping length (%d) exceeds Option count (%d) for setting %d at MappingLevel %d", #mapping, #option.Option, setting_id, mapping_level))
    end
  end
end

function GraphicsSettingSystem:_GetDeviceOptionDefaults()
  local mapping_level = self:GetDeviceMappingLevel()
  if nil == mapping_level then
    return {}
  end
  return self.DeviceOptionDefaultsLookup[mapping_level] or {}
end

function GraphicsSettingSystem:_ResolveLoadOptionValue(feature_id, setting_val)
  if feature_id ~= GraphicsEnum.ImageQuality or setting_val ~= GConst.QUALITY_CUSTOM then
    return setting_val
  end
  local preset = self.SavedGraphicsSetting and self.SavedGraphicsSetting.PresetBeforeCustom
  if type(preset) == "number" and preset >= GConst.QUALITY_HIGHEST and preset <= GConst.QUALITY_MAX_PRESET then
    return preset
  end
  local default_val = _SP.GameSettingSystem:GetSettingDefaultValue(GraphicsEnum.ImageQuality)
  if type(default_val) == "number" then
    return default_val
  end
  return GConst.QUALITY_HIGHEST
end

function GraphicsSettingSystem:_HasSettingConfig(feature_id)
  local game_setting_system = _SP.GameSettingSystem
  local config_table = game_setting_system and game_setting_system._settingConfigTable
  return nil ~= config_table and nil ~= config_table[feature_id]
end

function GraphicsSettingSystem:_GetFeatureOptionLoad(feature_id)
  local load_arr = self.LoadFeatureLookup[feature_id]
  if nil == load_arr then
    return 0, nil
  end
  local setting_val
  if feature_id == GraphicsEnum.RayTracing then
    if not self.GPUSupportRT then
      return 0, nil
    end
    setting_val = self._sessionRTActive and 1 or 2
  elseif self:_HasSettingConfig(feature_id) then
    setting_val = _SP.GameSettingSystem:GetSettingValue(feature_id)
  else
    local src_id = self.LinkageSourceLookup[feature_id]
    if nil ~= src_id then
      setting_val = _SP.GameSettingSystem:GetSettingValue(src_id)
      setting_val = self:_ResolveLoadOptionValue(src_id, setting_val)
    end
  end
  if nil == setting_val then
    return 0, nil
  end
  setting_val = self:_ResolveLoadOptionValue(feature_id, setting_val)
  local idx = self:GetMappedFeatureVal(feature_id, setting_val)
  return load_arr[idx] or 0, setting_val
end

function GraphicsSettingSystem:_CalcCurrentLoad()
  local total_load = 0
  for feature_id in pairs(self.LoadFeatureLookup) do
    total_load = total_load + self:_GetFeatureOptionLoad(feature_id)
  end
  return total_load
end

function GraphicsSettingSystem:_GetLoadState()
  local mapping_level = self:GetDeviceMappingLevel()
  local level_info = mapping_level and self.LoadLevelLookup[mapping_level]
  local total = level_info and level_info.total
  if nil == total or total <= 0 then
    return nil
  end
  local load = self:_CalcCurrentLoad()
  local raw_percent = load / total * 100
  local green_max = level_info.green_max or GConst.LOAD_DEFAULT_GREEN_MAX
  local yellow_max = level_info.yellow_max or GConst.LOAD_DEFAULT_YELLOW_MAX
  if green_max >= yellow_max then
    green_max, yellow_max = GConst.LOAD_DEFAULT_GREEN_MAX, GConst.LOAD_DEFAULT_YELLOW_MAX
  end
  local state
  if raw_percent < green_max then
    state = GConst.EGraphicsLoadState.Green
  elseif raw_percent < yellow_max then
    state = GConst.EGraphicsLoadState.Yellow
  else
    state = GConst.EGraphicsLoadState.Red
  end
  return {
    percent = math.min(raw_percent, 100),
    raw_percent = raw_percent,
    state = state,
    load = load,
    total = total,
    green_max = green_max,
    yellow_max = yellow_max
  }
end

function GraphicsSettingSystem:GetCurrentLoadInfo()
  self:_EnsureDataReady()
  local load_info = self:_GetLoadState()
  if nil == load_info then
    return nil, nil
  end
  return load_info.percent, load_info.state
end

function GraphicsSettingSystem:_LogLoadDebug()
  local load_feature_count = 0
  for _ in pairs(self.LoadFeatureLookup) do
    load_feature_count = load_feature_count + 1
  end
  local mapping_level = self:GetDeviceMappingLevel()
  local level_info = mapping_level and self.LoadLevelLookup[mapping_level]
  local load_info = self:_GetLoadState()
  _SP.Logger.Log(string.format("[GraphicsLoad] pass done: features=%d, mappingLevel=%s, total=%s, " .. "hasLoadRelevantChange=%s, replayDone=%s, lastLoadState=%s, deferredByPopup=%s " .. "-> percent=%s state=%s", load_feature_count, tostring(mapping_level), tostring(level_info and level_info.total), tostring(self._hasLoadRelevantChange), tostring(self._bSettingReplayDone), tostring(self._lastLoadState), tostring(self._deferredByPopup), load_info and string.format("%.1f", load_info.percent) or "nil", load_info and tostring(load_info.state) or "nil"))
  self:LoadDebugPrint()
end

function GraphicsSettingSystem:LoadDebugPrint()
  self:_EnsureDataReady()
  local state_names = {
    [GConst.EGraphicsLoadState.Green] = "Green",
    [GConst.EGraphicsLoadState.Yellow] = "Yellow",
    [GConst.EGraphicsLoadState.Red] = "Red"
  }
  local lines = {}
  table.insert(lines, "==== GraphicsLoadDebugPrint BEGIN ====")
  table.insert(lines, string.format("MappingLevel    = %s", tostring(self:GetDeviceMappingLevel())))
  table.insert(lines, string.format("GPUSupportRT    = %s", tostring(self.GPUSupportRT)))
  table.insert(lines, string.format("SessionRTActive = %s", tostring(self._sessionRTActive)))
  local load_info = self:_GetLoadState()
  if nil == load_info then
    table.insert(lines, "Load = n/a (this mapping level has no TotalLoadInfo)")
  else
    table.insert(lines, string.format("Load = %d/%d (raw %.1f%%, shown %.0f%%) [%s] green<%d yellow<%d", load_info.load, load_info.total, load_info.raw_percent, load_info.percent, state_names[load_info.state] or "?", load_info.green_max, load_info.yellow_max))
    local load_ids = {}
    for feature_id in pairs(self.LoadFeatureLookup) do
      table.insert(load_ids, feature_id)
    end
    table.sort(load_ids)
    for _, feature_id in ipairs(load_ids) do
      local contribution, setting_val = self:_GetFeatureOptionLoad(feature_id)
      local mapped_idx = nil ~= setting_val and self:GetMappedFeatureVal(feature_id, setting_val) or nil
      table.insert(lines, string.format("  %d = %d (val=%s, idx=%s)", feature_id, contribution, tostring(setting_val), tostring(mapped_idx)))
    end
  end
  table.insert(lines, "==== GraphicsLoadDebugPrint END ====")
  local result = table.concat(lines, "\n")
  _SP.Logger.Log(result)
  return result
end

function GraphicsSettingSystem:_TryShowLoadWarningPopup()
  if not self._hasLoadRelevantChange then
    return
  end
  local load_info = self:_GetLoadState()
  if not self._bSettingReplayDone then
    self._bSettingReplayDone = true
    self._lastLoadState = load_info and load_info.state or nil
    _SP.Logger.Log("[GraphicsLoad] setting replay detected, load warning skipped")
    return
  end
  if self._deferredByPopup then
    return
  end
  if nil == load_info then
    return
  end
  local prev_state = self._lastLoadState
  local cur_state = load_info.state
  self._lastLoadState = cur_state
  local tips_state
  if cur_state == GConst.EGraphicsLoadState.Yellow and prev_state == GConst.EGraphicsLoadState.Green then
    tips_state = cur_state
  elseif cur_state == GConst.EGraphicsLoadState.Red and (prev_state == GConst.EGraphicsLoadState.Green or prev_state == GConst.EGraphicsLoadState.Yellow) then
    tips_state = cur_state
  end
  if nil == tips_state then
    return
  end
  _SP.Logger.Log(string.format("[GraphicsLoad] load state %s -> %s: %d/%d = %.1f%%, showing warning", tostring(prev_state), tostring(cur_state), load_info.load, load_info.total, load_info.raw_percent))
  self:_ShowLoadWarningPopup(load_info, tips_state)
end

function GraphicsSettingSystem:_ShowLoadWarningPopup(load_info, state)
  local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local popupSystem = currentModule and currentModule.SubModules and currentModule.SubModules.Popup and currentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem")
  if not popupSystem then
    _SP.Logger.LogWarn("GraphicsSettingSystem:_ShowLoadWarningPopup popupSystem not found, warning skipped")
    return
  end
  local content_id = GConst.LOAD_POPUP_TEXT_ID.YELLOW_CONTENT
  if state == GConst.EGraphicsLoadState.Red then
    content_id = GConst.LOAD_POPUP_TEXT_ID.RED_CONTENT
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(GConst.LOAD_POPUP_TEXT_ID.TITLE)
  args.content = _SP.MultiLanguageManager:TryGetLocalizedText(content_id, nil, math.floor(load_info.percent))
  args.ConfirmDescId = GConst.LOAD_POPUP_TEXT_ID.CONFIRM
  args.isNotShowClose = true
  popupSystem:OnOpenDialog(args)
end

function GraphicsSettingSystem:ProcessCVarCommand(command)
  for _, v in pairs(GConst.ScalabilityCommands) do
    if string.match(command, v) then
      UE.USPFunctionLibrary.SetCVar_CPP(command)
      return
    end
  end
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), command)
end

function GraphicsSettingSystem:ProcessCustomGCSetting(feature_id, setting_val)
  if self.FeatureIDs == nil then
    _SP.Logger.Log("GraphicsSettingSystem:ProcessCustomGCSetting feature_info is nil for feature_id: " .. tostring(feature_id))
    return false
  end
  local feature_info = self.FeatureIDs[feature_id]
  if nil ~= feature_info then
    if feature_id == GraphicsEnum.VSync then
      if setting_val == GConst.VSYNC_OFF then
        UE.USPFunctionLibrary.SetCVar_CPP(GConst.CVAR_VSYNC .. " 0")
        UE.UGameUserSettings.GetGameUserSettings():SetVSyncEnabled(false)
      elseif setting_val == GConst.VSYNC_ON then
        UE.USPFunctionLibrary.SetCVar_CPP(GConst.CVAR_VSYNC .. " 1")
        UE.UGameUserSettings.GetGameUserSettings():SetVSyncEnabled(true)
      end
    else
      local commands = feature_info[self:GetMappedFeatureKey(feature_id, setting_val)]
      if nil ~= commands then
        for _, cmd in pairs(commands) do
          if string.match(cmd, GConst.CVAR_VSYNC) then
            local num = string.match(cmd, "%d+")
            UE.UGameUserSettings.GetGameUserSettings():SetVSyncEnabled(1 == tonumber(num))
            UE.UGameUserSettings.GetGameUserSettings():ApplyNonResolutionSettings()
          else
            self:ProcessCVarCommand(cmd)
            if string.match(cmd, GConst.CVAR_MAX_FPS) then
              local num = string.match(cmd, "%d+")
              UE.UGameUserSettings.GetGameUserSettings():SetFrameRateLimit(tonumber(num))
              UE.UGameUserSettings.GetGameUserSettings():ApplyNonResolutionSettings()
            end
          end
        end
      end
    end
  else
    _SP.Logger.Log("GraphicsSettingSystem:ProcessCustomGCSetting feature_info is nil for feature_id: " .. tostring(feature_id))
  end
end

function GraphicsSettingSystem:_HandleAdvanceGCSettingChanged(feature_id, setting_val, is_default)
  local should_popup = feature_id == GraphicsEnum.FrameGeneration and not is_default and setting_val ~= GConst.FG_OFF and not self.SavedGraphicsSetting.FrameGenerationPopupShown
  should_popup = should_popup and setting_val ~= self._sessionLoadedFGMode
  if should_popup then
    local old_fg_mode = self.SavedGraphicsSetting.FGMode
    local sv = setting_val
    self:_ShowGraphicsPopup(function()
      self.SavedGraphicsSetting.FrameGenerationPopupShown = true
      self:_MarkSavedDirty()
      _SP.GameSettingSystem:SetSettingValue(GraphicsEnum.FrameGeneration, sv, true)
    end, function()
      _SP.GameSettingSystem:SetSettingValue(GraphicsEnum.FrameGeneration, old_fg_mode)
    end)
  else
    self:ProcessAdvanceGCSetting(feature_id, setting_val)
  end
end

function GraphicsSettingSystem:ProcessAdvanceGCSetting(feature_id, setting_val)
  if self.FeatureIDs == nil then
    _SP.Logger.Log("GraphicsSettingSystem:ProcessAdvanceGCSetting feature_info is nil for feature_id: " .. tostring(feature_id))
    return false
  end
  local feature_info = self.FeatureIDs[feature_id]
  if nil ~= feature_info then
    if feature_id == GraphicsEnum.FrameGeneration then
      if not self.bHasHotupdated then
        _SP.Logger.Log("GraphicsSettingSystem: skip FrameGeneration cvar before hotupdate finished")
      else
        self:_ApplyFrameGenerationCVar(setting_val)
      end
      self.SavedGraphicsSetting.FGMode = setting_val
      self:_MarkSavedDirty()
    elseif feature_id == GraphicsEnum.FrameGenerationRate then
      local fg_mode = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGeneration)
      if not self:_IsFrameGenerationEnabledForValue(fg_mode) then
        return
      end
      local cvar_pattern
      if self._sessionLoadedFGMode == GConst.FG_DLSS then
        cvar_pattern = "^r%.Streamline%.DLSSG%."
      elseif self._sessionLoadedFGMode == GConst.FG_XESS then
        cvar_pattern = "^r%.XeFG%."
      else
        return
      end
      local commands = feature_info[self:GetMappedFeatureKey(feature_id, setting_val)]
      if nil == commands then
        return
      end
      for _, cmd in pairs(commands) do
        if nil ~= string.match(tostring(cmd), cvar_pattern) then
          self:ProcessCVarCommand(cmd)
        end
      end
    elseif feature_id == GraphicsEnum.SuperResolution then
      local commands = feature_info[self:GetMappedFeatureKey(feature_id, setting_val)]
      if nil ~= commands and nil ~= commands[1] then
        for _, cmd in pairs(commands) do
          self:ProcessCVarCommand(cmd)
        end
        if not self:IsSROptBlocked() then
          self.SavedGraphicsSetting.SuperResolutionQuality = setting_val
          self:_MarkSavedDirty()
        end
      end
    else
      local commands = feature_info[self:GetMappedFeatureKey(feature_id, setting_val)]
      if nil ~= commands then
        for _, cmd in pairs(commands) do
          self:ProcessCVarCommand(cmd)
        end
      end
    end
  else
    _SP.Logger.Log("GraphicsSettingSystem:ProcessAdvanceGCSetting feature_info is nil for feature_id: " .. tostring(feature_id))
  end
end

function GraphicsSettingSystem:_ApplyFrameGenerationCVar(setting_val)
  local feature_info = self.FeatureIDs and self.FeatureIDs[GraphicsEnum.FrameGeneration]
  if nil == feature_info then
    _SP.Logger.Log("GraphicsSettingSystem:_ApplyFrameGenerationCVar feature_info is nil")
    return
  end
  if setting_val ~= GConst.FG_OFF and setting_val ~= GConst.FG_DLSS and setting_val ~= GConst.FG_FSR and setting_val ~= GConst.FG_XESS then
    setting_val = GConst.FG_OFF
  end
  local exec_val = setting_val
  if setting_val ~= GConst.FG_OFF and setting_val ~= self._sessionLoadedFGMode then
    exec_val = GConst.FG_OFF
  end
  local commands = feature_info[self:GetMappedFeatureKey(GraphicsEnum.FrameGeneration, exec_val)]
  if nil ~= commands then
    _SP.Logger.Log(string.format("GraphicsSettingSystem:_ApplyFrameGenerationCVar apply setting_val=%s exec_val=%s", tostring(setting_val), tostring(exec_val)))
    for _, cmd in pairs(commands) do
      self:ProcessCVarCommand(cmd)
    end
  end
end

function GraphicsSettingSystem:ProcessDisplayMode(feature_id, setting_val)
  if self.FeatureIDs == nil then
    _SP.Logger.Log("GraphicsSettingSystem:ProcessDisplayMode feature_info is nil for feature_id: " .. tostring(feature_id))
    return false
  end
  local feature_info = self.FeatureIDs[feature_id]
  if nil ~= feature_info then
    local resolutions = UE.USPFunctionLibrary.GetSupportResolutions_CPP(setting_val)
    local display_mode = "WindowedFullScreen"
    if setting_val == GConst.DISPLAY_WINDOWED then
      display_mode = "Windowed"
    end
    _SP.Logger.Log("GraphicsSettingSystem:ProcessDisplayMode set display mode to " .. display_mode)
    local split_array = _SP.SPUtil.split(resolutions, "#")
    if nil ~= split_array then
      for _, v in pairs(split_array) do
        _SP.Logger.Log(v)
      end
    end
    self:InitResolutionsInfo(setting_val)
    UE.UGameUserSettings.GetGameUserSettings():SetFullscreenMode(setting_val)
    UE.UGameUserSettings.GetGameUserSettings():ApplyResolutionSettings(false)
  end
end

function GraphicsSettingSystem:ProcessResolution(feature_id, setting_val)
  if self.FeatureIDs == nil then
    _SP.Logger.Log("GraphicsSettingSystem:ProcessResolution feature_info is nil for feature_id: " .. tostring(feature_id))
    return false
  end
  local feature_info = self.FeatureIDs[feature_id]
  if nil ~= feature_info then
    local resolution = self.ResolutionsInfo[setting_val]
    if nil ~= resolution then
      local width, height = string.match(resolution, "(%d+)%D+(%d+)")
      if nil ~= width and nil ~= height then
        width = tonumber(width)
        height = tonumber(height)
        _SP.Logger.Log("GraphicsSettingSystem:ProcessResolution SetScreenResolution to " .. resolution)
        UE.UGameUserSettings.GetGameUserSettings():SetScreenResolution(UE.FIntPoint(width, height))
        UE.UGameUserSettings.GetGameUserSettings():ApplyResolutionSettings(false)
        if self._onCurrentResolutionChangedDelegate then
          self._onCurrentResolutionChangedDelegate:Broadcast(width, height)
        end
      end
    end
  end
end

function GraphicsSettingSystem:GetCurrentResolution()
  local display_mode = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.DisplayMode)
  if display_mode == GConst.DISPLAY_WINDOWED then
    local setting_val = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.Resolution)
    local resolution = self.ResolutionsInfo and self.ResolutionsInfo[setting_val]
    if nil ~= resolution then
      local width, height = string.match(resolution, "(%d+)%D+(%d+)")
      if nil ~= width and nil ~= height then
        return tonumber(width), tonumber(height)
      end
    end
  end
  local screen_res = UE.UGameUserSettings.GetGameUserSettings():GetDisplayPrimaryResolution()
  if nil ~= screen_res then
    return screen_res.X, screen_res.Y
  end
  return nil, nil
end

function GraphicsSettingSystem.ComputeValueByRange(value, min_value, max_value)
  return min_value + value / 100 * (max_value - min_value)
end

function GraphicsSettingSystem.ComputeValueByRangeWithMidPoint(value, min_value, max_value, mid_value, mid_value_clamp)
  if mid_value_clamp < min_value or max_value < mid_value_clamp then
    return 1
  end
  if max_value > 100 then
    return 1
  end
  if mid_value < value then
    return mid_value_clamp + (value - mid_value) / (100 - mid_value) * (max_value - mid_value_clamp)
  else
    return min_value + value / mid_value * (mid_value_clamp - min_value)
  end
end

function GraphicsSettingSystem:_ApplyColorCvar(cvar_name, value, log_name, setting_val)
  local cmd = cvar_name .. " " .. tostring(value)
  _SP.Logger.Log(string.format("GraphicsSettingSystem:Process%s setting val %f, cmd: %s", log_name, setting_val, cmd))
  self:ProcessCVarCommand(cmd)
end

function GraphicsSettingSystem:ProcessBrightness(setting_val)
  local output_gain = self.ComputeValueByRange(setting_val, GConst.COLOR_BRIGHTNESS_MIN, GConst.COLOR_BRIGHTNESS_MAX)
  self:_ApplyColorCvar(GConst.CVAR_OUTPUT_GAIN, output_gain, "Brightness", setting_val)
end

function GraphicsSettingSystem:ProcessSaturation(setting_val)
  local output_saturation = self.ComputeValueByRangeWithMidPoint(setting_val, GConst.COLOR_SATURATION_MIN, GConst.COLOR_SATURATION_MAX, GConst.COLOR_SATURATION_MID, GConst.COLOR_SATURATION_MID_CLAMP)
  self:_ApplyColorCvar(GConst.CVAR_OUTPUT_SATURATION, output_saturation, "Saturation", setting_val)
end

function GraphicsSettingSystem:ProcessContrast(setting_val)
  local output_contrast = self.ComputeValueByRange(setting_val, GConst.COLOR_CONTRAST_MIN, GConst.COLOR_CONTRAST_MAX)
  self:_ApplyColorCvar(GConst.CVAR_OUTPUT_CONTRAST, output_contrast, "Contrast", setting_val)
end

function GraphicsSettingSystem:_HandleRayTracingSettingChanged(setting_val, is_default)
  local should_popup = not is_default and not self.SavedGraphicsSetting.RayTracingPopupShown
  if should_popup then
    local platform_folder = self:_GetPlatformConfigFolder()
    local ini_val = UE.USPFunctionLibrary.GetIniConfig("Config/" .. platform_folder .. "/GameUserSettings.ini", "RayTracing", "r.RayTracing.EnableInGame", _SP.PathUtil.DirectoryType.Saved)
    should_popup = 1 == setting_val ~= ("True" == ini_val)
  end
  if should_popup then
    self._deferredByPopup = true
    local old_rt_val = self.SavedGraphicsSetting.RayTracingEnabled and 1 or 2
    local sv = setting_val
    self:_ShowGraphicsPopup(function()
      self:ProcessRayTracingSetting(sv)
      self.SavedGraphicsSetting.RayTracingPopupShown = true
      self:_MarkSavedDirty()
    end, function()
      _SP.GameSettingSystem:SetSettingValue(GraphicsEnum.RayTracing, old_rt_val)
    end)
  else
    self:ProcessRayTracingSetting(setting_val)
  end
end

function GraphicsSettingSystem:ProcessRayTracingSetting(setting_val)
  self.SavedGraphicsSetting.RayTracingEnabled = 1 == setting_val
  self:_MarkSavedDirty()
  if not self.SavedGraphicsSetting.RayTracingCVarApplied then
    self.SavedGraphicsSetting.RayTracingCVarApplied = true
    self:_MarkSavedDirty()
    self:ProcessCustomGCSetting(GraphicsEnum.RayTracing, setting_val)
  end
end

function GraphicsSettingSystem:ProcessTextureQualitySetting(Quality_Level)
  local level = self:GetTextureQuality(Quality_Level)
  local commands = self:GetFeatureInfo(level)
  for _, v in pairs(commands) do
    self:ProcessCVarCommand(v)
  end
end

function GraphicsSettingSystem:InitResolutionsInfo(display_mode)
  self.ResolutionsInfo = {}
  local support_res = UE.USPFunctionLibrary.GetSupportResolutions_CPP(display_mode)
  local split_array = _SP.SPUtil.split(support_res, "#")
  if nil ~= split_array then
    local config_resolutions = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay, GConst.RESOLUTION_CONFIG_ROW_ID)
    if nil ~= config_resolutions and nil ~= config_resolutions.OptionDisplay then
      for k, v in pairs(config_resolutions.OptionDisplay) do
        local display_content = _SP.MultiLanguageManager:GetLanguageTransData(v)
        if nil ~= display_content then
          local dis_width, dis_height = string.match(display_content, "(%d+)%D+(%d+)")
          if nil ~= dis_width and nil ~= dis_height then
            for _, res in pairs(split_array) do
              local width, height = string.match(res, "(%d+)%D+(%d+)")
              if nil ~= width and nil ~= height and dis_width == width and dis_height == height then
                self.ResolutionsInfo[k] = res
              end
            end
          end
        end
      end
    end
  end
end

function GraphicsSettingSystem:RefreshResolutionOption(setting_val, setting_changes, option_item, current_display_mode)
  local display_mode = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.DisplayMode)
  if nil == display_mode then
    display_mode = current_display_mode
  end
  if setting_changes[GraphicsEnum.DisplayMode] ~= nil then
    local screen_mode_val = setting_changes[GraphicsEnum.DisplayMode]
    if screen_mode_val >= 0 and screen_mode_val <= 2 then
      display_mode = screen_mode_val
    else
      _SP.Logger.Log(string.format("GraphicsSettingSystem: Get invalid display mode from setting_changes table %s", tostring(display_mode)))
    end
  end
  if nil == self.PreviousDisplayModeForRes then
    self.PreviousDisplayModeForRes = display_mode
  end
  if display_mode ~= self.PreviousDisplayModeForRes then
    if display_mode == GConst.DISPLAY_WINDOWED then
      if self.SavedGraphicsSetting and self.SavedGraphicsSetting.WindowedResolution then
        setting_val = self.SavedGraphicsSetting.WindowedResolution
        setting_changes[GraphicsEnum.Resolution] = setting_val
      end
    else
      local cached_res = self.SavedGraphicsSetting and self.SavedGraphicsSetting.FullScreenResolution
      if nil ~= cached_res then
        setting_val = cached_res
        setting_changes[GraphicsEnum.Resolution] = setting_val
      else
        setting_val = nil
        setting_changes[GraphicsEnum.Resolution] = nil
      end
    end
    self.PreviousDisplayModeForRes = display_mode
  end
  self:InitResolutionsInfo(display_mode)
  local screen_res
  if display_mode == GConst.DISPLAY_WINDOWED then
    option_item.bValid = 1
    screen_res = UE.USPFunctionLibrary.GetViewportSize()
  else
    option_item.bValid = 0
    screen_res = UE.UGameUserSettings.GetGameUserSettings():GetDisplayPrimaryResolution()
  end
  local default_k, supported_smallest_res_idx
  for k1, _ in pairs(option_item.Option) do
    if nil == self.ResolutionsInfo[k1] then
      option_item.Option[k1] = 0
    else
      if nil == supported_smallest_res_idx then
        supported_smallest_res_idx = k1
      else
        local width, height = string.match(self.ResolutionsInfo[k1], "(%d+)%D+(%d+)")
        local smallest_width, smallest_height = string.match(self.ResolutionsInfo[supported_smallest_res_idx], "(%d+)%D+(%d+)")
        if tonumber(width) < tonumber(smallest_width) and tonumber(height) < tonumber(smallest_height) then
          supported_smallest_res_idx = k1
        end
      end
      if nil == default_k then
        local width, height = string.match(self.ResolutionsInfo[k1], "(%d+)%D+(%d+)")
        if nil ~= screen_res and tonumber(width) <= screen_res.X and tonumber(height) <= screen_res.Y then
          default_k = k1
        end
      end
      if setting_val == k1 then
        default_k = k1
      end
    end
  end
  if display_mode ~= GConst.DISPLAY_WINDOWED and nil == setting_val then
    local cached_res = self.SavedGraphicsSetting and self.SavedGraphicsSetting.FullScreenResolution
    if nil ~= cached_res and option_item.Option and option_item.Option[cached_res] and 0 ~= option_item.Option[cached_res] then
      default_k = cached_res
    end
  end
  if nil ~= default_k then
    option_item.Default = default_k
  elseif nil ~= supported_smallest_res_idx then
    option_item.Default = supported_smallest_res_idx
  else
    local config_resolutions = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SettingTypeDiscreteDisplay, GConst.RESOLUTION_CONFIG_ROW_ID)
    local bMatched = false
    for k, v in pairs(config_resolutions.OptionDisplay) do
      local display_content = _SP.MultiLanguageManager:GetLanguageTransData(v)
      local dis_width, dis_height = string.match(display_content, "(%d+)%D+(%d+)")
      if tonumber(dis_width) <= screen_res.X and tonumber(dis_height) <= screen_res.Y then
        option_item.Option[k] = 1
        option_item.Default = k
        bMatched = true
        break
      end
    end
    if not bMatched then
      local smallest_index = _SP.SPUtil.TableSize(config_resolutions.OptionDisplay)
      option_item.Option[smallest_index] = 1
      option_item.Default = smallest_index
    end
  end
  if display_mode ~= GConst.DISPLAY_WINDOWED and self.SavedGraphicsSetting.FullScreenResolution ~= option_item.Default then
    self.SavedGraphicsSetting.FullScreenResolution = option_item.Default
    self:SaveCustomGraphicsQuality()
  end
end

function GraphicsSettingSystem:InitGraphicsQualityOption(setting_val, is_default_val, default_option, graphics_options, setting_changes)
  local default_gc_quality
  local level_values_applied = false
  if true == is_default_val or nil == setting_val then
    default_gc_quality = self:GetGraphicsSettingValByDefault()
  else
    default_gc_quality = setting_val
  end
  if nil == default_gc_quality then
    default_gc_quality = default_option[GraphicsEnum.ImageQuality].Default
    _SP.Logger.LogError(string.format("GraphicsSettingSystem:Can not get default_gc_quality,Set default value to %s", tostring(default_gc_quality)))
  end
  if true == is_default_val then
    setting_changes[GraphicsEnum.ImageQuality] = default_gc_quality
  end
  if nil == self.PreGraphicsQuality then
    self.PreGraphicsQuality = default_gc_quality
  end
  local need_apply_preset = default_gc_quality ~= self.PreGraphicsQuality or self:_IsImageQualityInChangeSet() and self._DeviceInfoReadyForMatch ~= false
  if default_gc_quality ~= GConst.QUALITY_CUSTOM and need_apply_preset then
    self:ChgToCustomOpt(graphics_options, setting_changes, default_gc_quality)
    level_values_applied = true
  end
  return default_gc_quality, level_values_applied
end

function GraphicsSettingSystem:ChgToCustomOpt(graphics_options, setting_changes, default_gc_quality)
  local gc_levels = self._GCLevelsCache[default_gc_quality] or {}
  if self.CustomFeatureIds ~= nil and #self.CustomFeatureIds > 0 then
    for _, custom_id in pairs(self.CustomFeatureIds) do
      local cached = gc_levels[custom_id]
      local custom_setting_val = cached and cached.raw or nil
      if nil ~= custom_setting_val then
        setting_changes[custom_id] = custom_setting_val
        if custom_id == GraphicsEnum.SuperResolutionTechnology then
          self.previous_AA_Mode = self.AAMode
          self.AAMode = custom_setting_val
        end
      end
    end
  end
end

function GraphicsSettingSystem:GetCustomGCLevelByTextureQuality(feature_id, texture_quality)
  local level = self:GetTextureQuality(texture_quality)
  local gc_level_setting = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GraphicsLevelSetting, level)
  if nil ~= gc_level_setting and nil ~= gc_level_setting.FeatureInfo then
    for _, v in pairs(gc_level_setting.FeatureInfo) do
      local splited = _SP.SPUtil.split(v, ":")
      if splited and 2 == #splited and tonumber(splited[1]) == feature_id then
        return self:GetMappedFeatureVal(feature_id, tonumber(splited[2]) + 1)
      end
    end
  end
  return nil
end

function GraphicsSettingSystem:GetAllCustomGCLevels(texture_quality)
  local level = self:GetTextureQuality(texture_quality)
  local gc_level_setting = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GraphicsLevelSetting, level)
  local result = {}
  if nil ~= gc_level_setting and nil ~= gc_level_setting.FeatureInfo then
    for _, v in pairs(gc_level_setting.FeatureInfo) do
      local splited = _SP.SPUtil.split(v, ":")
      if splited and 2 == #splited then
        local fid = tonumber(splited[1])
        local raw_val = tonumber(splited[2]) + 1
        result[fid] = {
          raw = raw_val,
          mapped = self:GetMappedFeatureVal(fid, raw_val)
        }
      end
    end
  end
  local linked_additions = {}
  for fid, entry in pairs(result) do
    local linked = self.LinkageTriggerLookup[fid]
    if linked then
      for _, lid in ipairs(linked) do
        if nil == result[lid] and nil == linked_additions[lid] then
          _SP.Logger.Log(string.format("[LinkageTrigger] Cache: %d -> %d, raw_val=%d, mapped=%d", fid, lid, entry.raw, self:GetMappedFeatureVal(lid, entry.raw)))
          linked_additions[lid] = {
            raw = entry.raw,
            mapped = self:GetMappedFeatureVal(lid, entry.raw)
          }
        end
      end
    end
  end
  for lid, entry in pairs(linked_additions) do
    result[lid] = entry
  end
  return result
end

function GraphicsSettingSystem:_BuildGCLevelsCache()
  if self.GCLevelsCacheInitialized then
    return
  end
  local device = self:FindMatchedDeviceSetting()
  if self._DeviceInfoReadyForMatch == false then
    return
  end
  self.GCLevelsCacheInitialized = true
  self._GCLevelsCache = {}
  local is_predicted = nil ~= device and true == PredictedRowIDs[device.ID]
  if is_predicted then
    self.GPUSupportRT = GraphicsRayTracingUtil.Evaluate(self:_GetEffectivePlatform())
  else
    self.GPUSupportRT = nil ~= device and 1 == device.EnableRT
  end
  local max_quality = device and device.LevelSetting and #device.LevelSetting > 0 and #device.LevelSetting or GConst.QUALITY_MAX_PRESET
  for quality = GConst.QUALITY_HIGHEST, max_quality do
    self._GCLevelsCache[quality] = self:GetAllCustomGCLevels(quality)
  end
  if nil == next(self._GCLevelsCache) then
    _SP.Logger.LogWarn("GraphicsSettingSystem:_BuildGCLevelsCache: There is no item added to the GCLevelsCache")
  end
end

function GraphicsSettingSystem:SettingDebugPrint()
  local plat = self:_GetEffectivePlatform()
  local is_mobile = "Android" == plat or "IOS" == plat
  local plat_names = is_mobile and GConst.DebugNames_Mobile_CN or GConst.DebugNames_PC_CN
  local names = {}
  for k, v in pairs(GConst.DebugNames_Common_CN) do
    names[k] = v
  end
  for k, v in pairs(plat_names) do
    names[k] = v
  end
  local ids = {}
  for id in pairs(names) do
    table.insert(ids, id)
  end
  table.sort(ids)
  local max_dw = 0
  for _, id in ipairs(ids) do
    local dw = #names[id] * 2 / 3 + 8
    if max_dw < dw then
      max_dw = dw
    end
  end
  local lines = {}
  for _, id in ipairs(ids) do
    local name = names[id]
    local dw = #name * 2 / 3 + 8
    local val = _SP.GameSettingSystem:GetSettingValue(id)
    local val_str
    if id == GraphicsEnum.Resolution then
      val_str = self.ResolutionsInfo and self.ResolutionsInfo[val] or tostring(val)
    else
      local opts = GConst.DebugOptionNames_CN[id]
      val_str = opts and opts[val] or tostring(val)
    end
    table.insert(lines, string.format("%s(%d)%s = %s", name, id, string.rep(" ", max_dw - dw + 4), val_str))
  end
  local pbc = tostring(_SP.DynamicScaleSystem:GetPresetBeforeCustom())
  table.insert(lines, string.format("PresetBeforeCustom%s = %s", string.rep(" ", max_dw - 14), pbc))
  local result = "==== GraphicsSettingDebugPrint BEGIN ====\n" .. table.concat(lines, "\n") .. [[

==== GraphicsSettingDebugPrint END ====]]
  _SP.Logger.Log(result)
  return result
end

function GraphicsSettingSystem:SettingDebugPrint_EN()
  local plat = self:_GetEffectivePlatform()
  local is_mobile = "Android" == plat or "IOS" == plat
  local plat_names = is_mobile and GConst.DebugNames_Mobile or GConst.DebugNames_PC
  local names = {}
  for k, v in pairs(GConst.DebugNames_Common) do
    names[k] = v
  end
  for k, v in pairs(plat_names) do
    names[k] = v
  end
  local ids = {}
  for id in pairs(names) do
    table.insert(ids, id)
  end
  table.sort(ids)
  local max_dw = 0
  for _, id in ipairs(ids) do
    local dw = #names[id] + 8
    if max_dw < dw then
      max_dw = dw
    end
  end
  local lines = {}
  for _, id in ipairs(ids) do
    local name = names[id]
    local dw = #name + 8
    local val = _SP.GameSettingSystem:GetSettingValue(id)
    local val_str
    if id == GraphicsEnum.Resolution then
      val_str = self.ResolutionsInfo and self.ResolutionsInfo[val] or tostring(val)
    else
      local opts = GConst.DebugOptionNames[id]
      val_str = opts and opts[val] or tostring(val)
    end
    table.insert(lines, string.format("%s(%d)%s = %s", name, id, string.rep(" ", max_dw - dw + 4), val_str))
  end
  local pbc = tostring(_SP.DynamicScaleSystem:GetPresetBeforeCustom())
  table.insert(lines, string.format("PresetBeforeCustom%s = %s", string.rep(" ", max_dw - 18), pbc))
  table.insert(lines, string.format("FGMode = %s", tostring(self._sessionLoadedFGMode)))
  table.insert(lines, string.format("RayTracingEnabled = %s", tostring(self.SavedGraphicsSetting.RayTracingEnabled)))
  local result = table.concat(lines, "\n")
  return result
end

function GraphicsSettingSystem:DeviceDebugPrint()
  local gpu = UE.FCollInfoExtension.GetGPU_CPP()
  local device_model = ""
  local common_info = _SP.TrackSystem:GetDecodedCommonInfo()
  if nil ~= common_info then
    device_model = common_info.device_model
  end
  local cached = self._CachedDeviceSetting
  local result = string.format("DeviceDebugPrint: [Hardware] platform=%s device_model=%s gpu=%s | [ActiveConfig] DeviceID=%s DeviceModel=%s GPU=%s", tostring(_SP.GEnv.Platform), tostring(device_model), tostring(gpu), tostring(cached and cached.ID or "none"), tostring(cached and cached.DeviceModel or "none"), tostring(cached and cached.GPU or "none"))
  _SP.Logger.Log(result)
  return result
end

function GraphicsSettingSystem:_NormalizeHardwareString(str)
  if type(str) ~= "string" then
    return ""
  end
  if self:_GetEffectivePlatform() == "Android" then
    return UE.USPFunctionLibrary.NormalizeHardwareAOS_CPP(str)
  end
  return UE.USPFunctionLibrary.NormalizeHardware_CPP(str)
end

function GraphicsSettingSystem:_PrecomputeHardware(str)
  if type(str) ~= "string" then
    return nil
  end
  local trim = str:match("^%s*(.-)%s*$")
  if "" == trim then
    trim = nil
  end
  local norm = self:_NormalizeHardwareString(str)
  if "" == norm then
    norm = nil
  end
  if nil == trim and nil == norm then
    return nil
  end
  return {trim = trim, norm = norm}
end

function GraphicsSettingSystem:_FuzzyMatchRound(u_trim, u_norm, t_trim, t_norm)
  if nil == u_trim and nil == u_norm then
    return 0
  end
  if nil ~= u_trim and nil ~= t_trim and u_trim == t_trim then
    return 1
  end
  if nil ~= u_norm and nil ~= t_norm and "" ~= t_norm then
    if u_norm == t_norm then
      return 2
    elseif nil ~= t_norm:find(u_norm, 1, true) or nil ~= u_norm:find(t_norm, 1, true) then
      return 3
    end
  end
  return 0
end

function GraphicsSettingSystem:_GetCpuCoreCount()
  local lib = UE.USPFunctionLibrary
  if nil == lib or nil == lib.GetCpuCoreCount then
    return nil
  end
  return lib.GetCpuCoreCount()
end

function GraphicsSettingSystem:_GetCpuCoreMaxFreq(i)
  local bridge = UE.FPerfSightLuaExt
  if nil == bridge or nil == bridge.GetCpuMaxFreq then
    return nil
  end
  return bridge.GetCpuMaxFreq(i)
end

function GraphicsSettingSystem:_GetDeviceMemoryGB()
  local lib = UE.USPFunctionLibrary
  if nil == lib or nil == lib.GetDeviceMemoryGB then
    return nil
  end
  return lib.GetDeviceMemoryGB()
end

function GraphicsSettingSystem:_IsPerfSightSdkReady()
  return _SP.PerfSightSystem ~= nil and _SP.PerfSightSystem:IsInited() == true
end

function GraphicsSettingSystem:_MobileTierByThreshold(value, highThreshold, midThreshold)
  if highThreshold <= value then
    return GConst.GPU_TIER_TOP_INDEX
  end
  if midThreshold <= value then
    return GConst.GPU_TIER_MID_INDEX
  end
  return GConst.GPU_TIER_LOW_INDEX
end

function GraphicsSettingSystem:_ResolveMobileTierByMemory(platform, source)
  local memGB = self:_GetDeviceMemoryGB()
  if type(memGB) ~= "number" or memGB <= 0 then
    return nil, source, string.format("\229\134\133\229\173\152\229\143\150\229\128\188\233\157\158\230\179\149\230\136\150\228\184\141\229\143\175\231\148\168 memGB=%s", tostring(memGB)), false
  end
  local thresholds = GConst.PERF_TIER_MEM_GB[platform]
  if nil == thresholds then
    return nil, source, string.format("\229\185\179\229\143\176 %s \230\151\160\229\134\133\229\173\152\233\152\136\229\128\188\233\133\141\231\189\174", tostring(platform)), false
  end
  local tier = self:_MobileTierByThreshold(memGB, thresholds[1], thresholds[2])
  return tier, source, string.format("memGB=%d", memGB), true
end

function GraphicsSettingSystem:_ResolveMobileTierByFreq()
  local coreCount = self:_GetCpuCoreCount()
  if type(coreCount) ~= "number" or coreCount <= 0 then
    return nil, string.format("\230\160\184\229\191\131\230\149\176\228\184\141\229\143\175\231\148\168\230\136\150\233\157\158\230\179\149 coreCount=%s", tostring(coreCount))
  end
  local sum = 0
  local cores = {}
  for i = 0, coreCount - 1 do
    local freq = self:_GetCpuCoreMaxFreq(i)
    cores[#cores + 1] = tostring(freq)
    if type(freq) ~= "number" or freq < GConst.CPU_CORE_MHZ_MIN or freq > GConst.CPU_CORE_MHZ_MAX then
      return nil, string.format("coreCount=%d cores=[%s] \229\173\152\229\156\168\232\182\138\231\149\140\230\160\184\239\188\140\230\148\190\229\188\131\233\162\145\231\142\135\232\183\175\229\190\132", coreCount, table.concat(cores, ","))
    end
    sum = sum + freq
  end
  local tier = self:_MobileTierByThreshold(sum, GConst.PERF_TIER_CPU_MHZ[1], GConst.PERF_TIER_CPU_MHZ[2])
  return tier, string.format("coreCount=%d cores=[%s] sum=%dMHz(%.2fGHz)", coreCount, table.concat(cores, ","), sum, sum * 0.001)
end

function GraphicsSettingSystem:_GetMobilePerfTier(platform)
  if self._MobilePerfTierCache == nil then
    self._MobilePerfTierCache = {}
  end
  local cached = self._MobilePerfTierCache[platform]
  if nil ~= cached then
    return cached.tier, cached.source, false
  end
  local tier, source, detail, cacheable, transient
  if "IOS" == platform then
    tier, source, detail, cacheable = self:_ResolveMobileTierByMemory(platform, GConst.MOBILE_TIER_SOURCE.MEM_IOS)
    transient = false
  elseif "Android" == platform then
    if not self:_IsPerfSightSdkReady() then
      _SP.Logger.LogFormat("[MobilePerfTier] PerfSight SDK \230\156\170\229\176\177\231\187\170\239\188\140\230\156\172\230\172\161\228\184\141\229\136\164\229\174\154\239\188\136\231\158\172\230\128\129\239\188\137platform=%s", tostring(platform))
      return nil, GConst.MOBILE_TIER_SOURCE.UNKNOWN, true
    end
    tier, detail = self:_ResolveMobileTierByFreq()
    if nil ~= tier then
      source, cacheable, transient = GConst.MOBILE_TIER_SOURCE.FREQ, true, false
    else
      local memTier, memSource, memDetail, memCacheable = self:_ResolveMobileTierByMemory(platform, GConst.MOBILE_TIER_SOURCE.MEM_ANDROID)
      tier, source, cacheable, transient = memTier, memSource, memCacheable, false
      detail = string.format("%s\239\188\155\233\128\128\232\183\175\239\188\154%s", tostring(detail), tostring(memDetail))
    end
  else
    _SP.Logger.LogFormat("[MobilePerfTier] \229\185\179\229\143\176\228\184\141\233\128\130\231\148\168\239\188\140\232\183\179\232\191\135\229\136\164\229\174\154 platform=%s", tostring(platform))
    return nil, GConst.MOBILE_TIER_SOURCE.UNKNOWN, false
  end
  if cacheable and nil ~= tier then
    self._MobilePerfTierCache[platform] = {tier = tier, source = source}
  end
  _SP.Logger.LogFormat("[MobilePerfTier] \229\136\164\229\174\154 tier=%s source=%s platform=%s %s", tostring(tier), tostring(source), tostring(platform), tostring(detail))
  return tier, source, transient
end

function GraphicsSettingSystem:_GetMobilePerfTierRowId(platform, tier)
  if nil == tier then
    return nil
  end
  local rowIds = GConst.MOBILE_PERF_TIER_ROW_ID[platform]
  if nil == rowIds then
    return nil
  end
  return rowIds[tier]
end

function GraphicsSettingSystem:_ResolvePcFallbackRow()
  local info = {
    integrated = false,
    vendor = "Invalid",
    tflops = 0,
    tier = GConst.GPU_TIER_NAMES[GConst.GPU_TIER_MID_INDEX],
    used_fallback = true,
    reason = "ok"
  }
  
  local function get_row(tier_index)
    local row_id = GConst.GPU_TIER_ROW_ID[tier_index]
    if nil == row_id then
      return nil
    end
    return self.GraphicsSettingTable[row_id]
  end
  
  local function fallback_mid(reason)
    info.reason = reason
    info.tier = GConst.GPU_TIER_NAMES[GConst.GPU_TIER_MID_INDEX]
    info.used_fallback = true
    return get_row(GConst.GPU_TIER_MID_INDEX), info
  end
  
  local lib = UE.USPFunctionLibrary
  if nil ~= lib and nil ~= lib.GetIsIntegrated and lib.GetIsIntegrated() == true then
    info.integrated = true
    info.tier = GConst.GPU_TIER_NAMES[GConst.GPU_TIER_LOW_INDEX]
    info.used_fallback = false
    return get_row(GConst.GPU_TIER_LOW_INDEX), info
  end
  if nil == lib or nil == lib.IsGpuHardwareAvailable then
    return fallback_mid("no_api")
  end
  info.status = lib.GetGpuHardwareStatusType and lib.GetGpuHardwareStatusType() or nil
  if true ~= lib.IsGpuHardwareAvailable() then
    return fallback_mid("unavailable")
  end
  local vendor = lib.GetGpuVendor()
  info.vendor = vendor
  if type(vendor) ~= "string" or nil == GConst.GPU_TIER_TFLOPS[vendor] then
    return fallback_mid("unknown_vendor")
  end
  local tflops = lib.GetGpuFP32TFlops()
  info.tflops = tflops
  if type(tflops) ~= "number" or tflops <= 0 then
    return fallback_mid("no_value")
  end
  if tflops > GConst.GPU_TIER_TFLOPS_MAX then
    return fallback_mid("bad_value")
  end
  local anchors = GConst.GPU_TIER_TFLOPS[vendor]
  local tier_index = #anchors
  for i = 1, #anchors - 1 do
    if tflops >= (anchors[i] + anchors[i + 1]) / 2 then
      tier_index = i
      break
    end
  end
  info.tier = GConst.GPU_TIER_NAMES[tier_index]
  info.used_fallback = false
  local row = get_row(tier_index)
  if nil == row then
    return fallback_mid("tier_row_missing")
  end
  return row, info
end

function GraphicsSettingSystem:PrintGpuTierFallback()
  local row, info = self:_ResolvePcFallbackRow()
  local boundaries = "n/a"
  local anchors = GConst.GPU_TIER_TFLOPS[info.vendor]
  if nil ~= anchors then
    boundaries = string.format("%.2f / %.2f", (anchors[1] + anchors[2]) / 2, (anchors[2] + anchors[3]) / 2)
  end
  local rt_support = GraphicsRayTracingUtil.Evaluate(self:_GetEffectivePlatform())
  _SP.Logger.LogFormat("[GpuTierFallback] integrated=%s status=%s vendor=%s tflops=%s | \228\184\173\231\130\185(TOP/MID, MID/LOW)=%s | tier=%s row=%s (Map=%s Def=%s RT=%s) used_fallback=%s reason=%s", tostring(info.integrated), tostring(info.status), tostring(info.vendor), tostring(info.tflops), boundaries, tostring(info.tier), tostring(row and row.ID), tostring(row and row.MappingLevel), tostring(row and row.DefaultLevel), tostring(rt_support), tostring(info.used_fallback), tostring(info.reason))
  return row, info
end

function GraphicsSettingSystem:PrintMobilePerfTier(platform)
  platform = platform or self:_GetEffectivePlatform()
  local memThresholds = GConst.PERF_TIER_MEM_GB[platform]
  local tier, source, transient = self:_GetMobilePerfTier(platform)
  local row_id = self:_GetMobilePerfTierRowId(platform, tier)
  local row = nil ~= row_id and self.GraphicsSettingTable[row_id] or nil
  _SP.Logger.LogFormat("[MobilePerfTier] platform=%s | \233\162\145\231\142\135\233\152\136\229\128\188 \233\171\152/\228\184\173=%s/%s MHz | \229\134\133\229\173\152\233\152\136\229\128\188 \233\171\152/\228\184\173=%s/%s GB | \229\141\149\230\160\184\229\140\186\233\151\180=[%s,%s] MHz | \233\187\152\232\174\164\232\161\140=%s", tostring(platform), tostring(GConst.PERF_TIER_CPU_MHZ[1]), tostring(GConst.PERF_TIER_CPU_MHZ[2]), tostring(memThresholds and memThresholds[1]), tostring(memThresholds and memThresholds[2]), tostring(GConst.CPU_CORE_MHZ_MIN), tostring(GConst.CPU_CORE_MHZ_MAX), tostring(self.DefaultDeviceID))
  _SP.Logger.LogFormat("[MobilePerfTier] \231\187\147\230\158\156 tier=%s source=%s transient=%s | rowId=%s row=%s (Map=%s Def=%s Lvl=%s)", tostring(tier), tostring(source), tostring(transient), tostring(row_id), tostring(row and row.ID), tostring(row and row.MappingLevel), tostring(row and row.DefaultLevel), tostring(row and row.Level))
  return tier, source, row
end

function GraphicsSettingSystem:ResetMobileTierCacheForTest()
  self._CachedDeviceSetting = nil
  self._MobilePerfTierCache = {}
  _SP.Logger.Log("[MobilePerfTier] \229\183\178\230\184\133\232\174\190\229\164\135\229\140\185\233\133\141\231\188\147\229\173\152\228\184\142\230\161\163\228\189\141 memo\239\188\140\228\184\139\230\172\161 FindMatchedDeviceSetting \229\176\134\233\135\141\232\183\145")
end

function GraphicsSettingSystem:FindMatchedDeviceSetting()
  if self._CachedDeviceSetting ~= nil then
    return self._CachedDeviceSetting
  end
  if nil == self.GraphicsSettingTable then
    return nil
  end
  local gpu = UE.FCollInfoExtension.GetGPU_CPP()
  local device_model = ""
  local device_info_ready = true
  _SP.Logger.Log("GraphicsSettingSystem:FindMatchedDeviceSetting device gpu info: " .. tostring(gpu))
  local effective_plat = self:_GetEffectivePlatform()
  if self.bPreviewPlatformActive then
    local dpName = UE.USPSystemFunctionLibrary.GetPreviewDeviceProfileName()
    if type(dpName) == "string" and "" ~= dpName then
      device_info_ready = true
    end
    if self.bPCDeviceProfilePreviewActive then
      gpu = dpName
    elseif "Android" == effective_plat or "IOS" == effective_plat then
      gpu = dpName
      device_model = dpName
    end
  end
  self._DeviceInfoReadyForMatch = device_info_ready
  local has_model_rows = false
  
  local function GetLocalDeviceName()
    if has_model_rows and nil ~= device_model and "" ~= device_model then
      return device_model
    end
    return gpu
  end
  
  local pre_gpu = self:_PrecomputeHardware(gpu)
  local pre_dm = self:_PrecomputeHardware(device_model)
  local u_gpu_trim, u_gpu_norm = pre_gpu and pre_gpu.trim, pre_gpu and pre_gpu.norm
  local u_dm_trim, u_dm_norm = pre_dm and pre_dm.trim, pre_dm and pre_dm.norm
  local best_dm_round, best_dm_row = 4
  local best_gpu_round, best_gpu_row = 4
  for _, v in pairs(self.GraphicsSettingTable) do
    if v.Plat == effective_plat then
      local processed = v.DeviceProcessedName
      if type(processed) ~= "string" or "" == processed then
        processed = nil
      end
      local has_gpu = "string" == type(v.GPU) and "" ~= v.GPU
      local has_dm = "string" == type(v.DeviceModel) and "" ~= v.DeviceModel
      if has_dm then
        has_model_rows = true
      end
      if nil == processed and (has_gpu or has_dm) then
        _SP.Logger.LogWarn(string.format("GraphicsSettingSystem:FindMatchedDeviceSetting \232\161\140 ID=%s \230\156\137\229\142\159\229\167\139\229\136\151\228\189\134\231\188\186 DeviceProcessedName\239\188\140\232\175\165\232\161\140\228\184\141\229\143\130\228\184\142 R2/R3", tostring(v.ID)))
      end
      if has_dm then
        local hit = self:_FuzzyMatchRound(u_dm_trim, u_dm_norm, v.DeviceModel, processed)
        if hit > 0 and best_dm_round > hit then
          best_dm_round, best_dm_row = hit, v
        end
      end
      if has_gpu then
        local hit = self:_FuzzyMatchRound(u_gpu_trim, u_gpu_norm, v.GPU, processed)
        if hit > 0 and best_gpu_round > hit then
          best_gpu_round, best_gpu_row = hit, v
        end
      end
    end
  end
  local best_row = best_dm_row or best_gpu_row
  if nil ~= best_row then
    self._CachedDeviceSetting = best_row
    return best_row
  end
  if "IOS" == effective_plat and nil ~= device_model then
    local stripped_model = device_model:gsub("[,_]", "")
    for _, v in pairs(self.GraphicsSettingTable) do
      if "IOS" == v.Plat and v.DeviceModel ~= nil and v.DeviceModel:gsub("[,_]", "") == stripped_model then
        self._CachedDeviceSetting = v
        return v
      end
    end
  end
  local fallback_reason
  if "Win64" == effective_plat then
    local fallback_row, tier_info = self:_ResolvePcFallbackRow()
    if nil ~= fallback_row then
      self._CachedDeviceSetting = fallback_row
      _SP.Logger.Log(string.format("GraphicsSettingSystem:FindMatchedDeviceSetting R4 fallback, row=%s tier=%s integrated=%s vendor=%s tflops=%s used_fallback=%s reason=%s", tostring(fallback_row.ID), tostring(tier_info.tier), tostring(tier_info.integrated), tostring(tier_info.vendor), tostring(tier_info.tflops), tostring(tier_info.used_fallback), tostring(tier_info.reason)))
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.local_device_name = GetLocalDeviceName()
      event_data.reason = tier_info.reason
      event_data.graphics_row_id = tostring(fallback_row.ID)
      local config = _SP.TrackSystem.Config
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.System_Process, config.CategoryType.Setting, config.SubCategoryType.Setting_Graphics_Level_Retrieve, event_data)
      return fallback_row
    end
    fallback_reason = "tier_row_missing"
  end
  local mobile_tier, mobile_tier_source, mobile_tier_transient = nil, nil, false
  if self:_IsMobilePlatform() then
    mobile_tier, mobile_tier_source, mobile_tier_transient = self:_GetMobilePerfTier(effective_plat)
    local tier_row_id = self:_GetMobilePerfTierRowId(effective_plat, mobile_tier)
    local tier_row = nil ~= tier_row_id and self.GraphicsSettingTable[tier_row_id] or nil
    if nil ~= tier_row then
      self._CachedDeviceSetting = tier_row
      _SP.Logger.LogFormat("GraphicsSettingSystem:FindMatchedDeviceSetting R5 mobile tier fallback, row=%s tier=%s source=%s platform=%s", tostring(tier_row.ID), tostring(mobile_tier), tostring(mobile_tier_source), tostring(effective_plat))
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.local_device_name = GetLocalDeviceName()
      event_data.reason = mobile_tier_source
      event_data.graphics_row_id = tostring(tier_row.ID)
      local config = _SP.TrackSystem.Config
      _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.System_Process, config.CategoryType.Setting, config.SubCategoryType.Setting_Graphics_Level_Retrieve, event_data)
      return tier_row
    end
    if nil ~= mobile_tier then
      fallback_reason = "tier_row_missing"
    end
  end
  local tier_pending = self:_IsMobilePlatform() and nil == mobile_tier and true == mobile_tier_transient
  local default_setting = self.GraphicsSettingTable[self.DefaultDeviceID]
  if device_info_ready and not tier_pending then
    self._CachedDeviceSetting = default_setting
    _SP.Logger.Log("GraphicsSettingSystem:FindMatchedDeviceSetting no match found, using default setting. device_model=" .. tostring(device_model) .. " gpu=" .. tostring(gpu))
    local default_row_id = nil ~= default_setting and default_setting.ID or self.DefaultDeviceID
    local track_reason = fallback_reason
    if nil == track_reason then
      if self:_IsMobilePlatform() then
        track_reason = GConst.FALLBACK_REASON.NO_METRIC
      else
        track_reason = GConst.FALLBACK_REASON.NO_PREDICTOR
      end
    end
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.local_device_name = GetLocalDeviceName()
    event_data.reason = track_reason
    event_data.graphics_row_id = tostring(default_row_id)
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.System_Process, config.CategoryType.Setting, config.SubCategoryType.Setting_Graphics_Level_Retrieve, event_data)
  end
  return default_setting
end

function GraphicsSettingSystem:FindMatchedSceneDetailSetting()
  if self._CachedSceneDetailSetting ~= nil then
    return self._CachedSceneDetailSetting
  end
  if nil == self.SceneDetailSettingTable then
    _SP.Logger.LogError("[\229\156\186\230\153\175\231\187\134\232\138\130] \233\133\141\231\189\174\232\161\168\230\156\170\229\138\160\232\189\189")
    return nil
  end
  local effective_plat = self:_GetEffectivePlatform()
  local cpu = UE.FCollInfoExtension.GetCPU_CPP()
  local device_info_ready = type(cpu) == "string" and "" ~= cpu
  local preview_device
  if self.bPreviewPlatformActive then
    local dp_name = UE.USPSystemFunctionLibrary.GetPreviewDeviceProfileName()
    preview_device = dp_name
    if type(dp_name) == "string" and "" ~= dp_name then
      cpu = dp_name
      device_info_ready = true
    end
  end
  _SP.Logger.LogFormat("[\229\156\186\230\153\175\231\187\134\232\138\130] \229\188\128\229\167\139\229\140\185\233\133\141\239\188\140\229\185\179\229\143\176=%s\239\188\140CPU=%s\239\188\140PreviewDevice=%s\239\188\140\232\174\190\229\164\135\228\191\161\230\129\175\229\176\177\231\187\170=%s", tostring(effective_plat), tostring(cpu), tostring(preview_device), tostring(device_info_ready))
  local pre_cpu = self:_PrecomputeHardware(cpu)
  local u_cpu_trim, u_cpu_norm = pre_cpu and pre_cpu.trim, pre_cpu and pre_cpu.norm
  local best_round, best_row = 4
  for _, v in pairs(self.SceneDetailSettingTable) do
    if tonumber(v.ID) ~= SceneDetailDefaultDeviceID.Win64 and "string" == type(v.CPU) and "" ~= v.CPU and device_info_ready then
      local processed = v.CPUProcessedName
      if type(processed) ~= "string" or "" == processed then
        processed = nil
        _SP.Logger.LogWarn(string.format("GraphicsSettingSystem:FindMatchedSceneDetailSetting \232\161\140 ID=%s \230\156\137 CPU \229\136\151\228\189\134\231\188\186 CPUProcessedName\239\188\140\232\175\165\232\161\140\228\184\141\229\143\130\228\184\142 R2/R3", tostring(v.ID)))
      end
      local r = self:_FuzzyMatchRound(u_cpu_trim, u_cpu_norm, v.CPU, processed)
      if r > 0 and best_round > r then
        best_round, best_row = r, v
      end
    end
  end
  if nil ~= best_row then
    self._CachedSceneDetailSetting = best_row
    _SP.Logger.LogFormat("[\229\156\186\230\153\175\231\187\134\232\138\130] \229\145\189\228\184\173\233\133\141\231\189\174\239\188\140ID=%s\239\188\140Level=%s", tostring(best_row.ID), tostring(best_row.Level))
    return best_row
  end
  local default_setting = self.SceneDetailSettingTable[SceneDetailDefaultDeviceID.Win64]
  if nil == default_setting then
    for _, v in pairs(self.SceneDetailSettingTable) do
      if tonumber(v.ID) == SceneDetailDefaultDeviceID.Win64 then
        default_setting = v
        break
      end
    end
  end
  local report_reason, report_device
  if device_info_ready then
    self._CachedSceneDetailSetting = default_setting
    report_reason, report_device = GConst.FALLBACK_REASON.PC_CPU_MATCH_MISS, cpu
  else
    local reported = self._NoCpuStringReportCount or 0
    if reported < UNREADY_REPORT_MAX then
      self._NoCpuStringReportCount = reported + 1
      report_reason, report_device = GConst.FALLBACK_REASON.PC_CPU_MATCH_NO_CPU_STRING, UE.FCollInfoExtension.GetGPU_CPP()
    end
  end
  if nil ~= report_reason then
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    event_data.local_device_name = report_device
    event_data.reason = report_reason
    event_data.graphics_row_id = tostring(default_setting and default_setting.ID or SceneDetailDefaultDeviceID.Win64)
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.System_Process, config.CategoryType.Setting, config.SubCategoryType.Setting_Graphics_Level_Retrieve, event_data)
  end
  _SP.Logger.LogFormat("[\229\156\186\230\153\175\231\187\134\232\138\130] \230\156\170\229\145\189\228\184\173\232\174\190\229\164\135\233\133\141\231\189\174\239\188\140\228\189\191\231\148\168\233\187\152\232\174\164\232\161\140\239\188\140ID=%s\239\188\140Level=%s\239\188\140\231\188\147\229\173\152\231\187\147\230\158\156=%s", tostring(default_setting and default_setting.ID), tostring(default_setting and default_setting.Level), tostring(device_info_ready))
  return default_setting
end

function GraphicsSettingSystem:GetDefaultSceneDetailLevel()
  local effective_plat = self:_GetEffectivePlatform()
  local default_device_id = SceneDetailDefaultDeviceID[effective_plat]
  local setting
  if self:_IsMobilePlatform() then
    setting = self:FindMatchedDeviceSetting()
    if nil == setting and nil ~= self.GraphicsSettingTable then
      setting = self.GraphicsSettingTable[default_device_id]
    end
    _SP.Logger.LogFormat("[\229\156\186\230\153\175\231\187\134\232\138\130] \228\189\191\231\148\168\229\158\139\229\143\183\233\133\141\231\189\174\239\188\140\229\185\179\229\143\176=%s\239\188\140ID=%s\239\188\140Level=%s", tostring(effective_plat), tostring(setting and setting.ID), tostring(setting and setting.Level))
  else
    setting = self:FindMatchedSceneDetailSetting()
  end
  local level = setting and tonumber(setting.Level) or nil
  if nil == level or level < 1 or level > 5 then
    local setting_id = setting and (setting.ID or setting.DeviceID)
    _SP.Logger.LogWarn(string.format("[\229\156\186\230\153\175\231\187\134\232\138\130] \233\187\152\232\174\164\231\173\137\231\186\167\230\151\160\230\149\136\239\188\140ID=%s\239\188\140Level=%s\239\188\140\229\155\158\233\128\128\229\136\1765", tostring(setting_id), tostring(setting and setting.Level)))
    return 5
  end
  return level
end

function GraphicsSettingSystem:GetTextureQuality(Quality_Setting)
  local device_setting = self:FindMatchedDeviceSetting()
  if nil ~= device_setting then
    if Quality_Setting <= #device_setting.LevelSetting then
      return device_setting.LevelSetting[Quality_Setting]
    else
      _SP.Logger.Log("GraphicsSettingSystem:GetTextureQuality " .. tostring(Quality_Setting) .. " is out of TextureQualitySetting data range")
    end
  end
  _SP.Logger.Log("GraphicsSettingSystem:GetTextureQuality failed, use default texture quality " .. tostring(self.DefaultTextureQuality))
  return self.DefaultTextureQuality
end

function GraphicsSettingSystem:GetFeatureInfo(level)
  local result = {}
  self:_EnsureDataReady()
  if self.FeatureIDs == nil then
    return result
  end
  local feature_setting = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GraphicsLevelSetting, level)
  if feature_setting and feature_setting.FeatureInfo then
    for _, v in pairs(feature_setting.FeatureInfo) do
      local splited = _SP.SPUtil.split(v, ":")
      if splited and 2 == #splited and splited[1] == tostring(GraphicsEnum.ImageQuality) then
        local fid = tonumber(splited[1])
        local feature_info = self.FeatureIDs[fid]
        if nil ~= feature_info then
          local setting_val = tonumber(splited[2]) + 1
          local mapped_key = self:GetMappedFeatureKey(fid, setting_val)
          if nil ~= feature_info[mapped_key] then
            for _, cmd in pairs(feature_info[mapped_key]) do
              table.insert(result, cmd)
            end
          end
        end
      end
    end
  end
  return result
end

function GraphicsSettingSystem:GetGraphicsSettingValByDefault()
  local device_setting = self:FindMatchedDeviceSetting()
  if nil ~= device_setting then
    for i, level in pairs(device_setting.LevelSetting) do
      if level == device_setting.DefaultLevel then
        return i
      end
    end
  end
  _SP.Logger.LogWarn("GraphicsSettingSystem:GetGraphicsSettingValByDefault failed, use high texture quality ")
  return GConst.DEFAULT_FALLBACK_QUALITY
end

function GraphicsSettingSystem:GetAllSavedGraphicsSettings()
  local result = {
    GraphicsQuality = GConst.QUALITY_HIGHEST,
    RayTracingEnabled = false,
    RayTracingCVarApplied = false,
    RayTracingPopupShown = false,
    FrameGenerationPopupShown = false
  }
  local data = _SP.LoadManager:LoadFileToString("LocalCache/GraphicsQuality.json", "GameSettingSystem", _SP.PathUtil.DirectoryType.Saved)
  if "" == data then
    result.SuperResolutionQuality = GConst.DEFAULT_FALLBACK_QUALITY
    result.AAModePrefs = self:_BuildDefaultAAModePrefs()
    return result
  end
  local tem_table = json.decode(data)
  if tem_table then
    result.GraphicsQuality = tem_table.GraphicsQuality or GConst.QUALITY_HIGHEST
    result.VSyncOn = tem_table.VSyncOn
    result.WindowedResolution = tem_table.WindowedResolution
    result.FullScreenResolution = tem_table.FullScreenResolution
    if tem_table.SuperResolutionQuality then
      result.SuperResolutionQuality = tem_table.SuperResolutionQuality
    else
      local tsr_prefs = tem_table.AAModePrefs and tem_table.AAModePrefs[GConst.SS_TSR]
      result.SuperResolutionQuality = tsr_prefs and tsr_prefs.SR or GConst.DEFAULT_FALLBACK_QUALITY
    end
    result.FGMode = tem_table.FGMode or GConst.FG_OFF
    result.RayTracingEnabled = tem_table.RayTracingEnabled or false
    result.RayTracingCVarApplied = tem_table.RayTracingCVarApplied or false
    result.RayTracingPopupShown = tem_table.RayTracingPopupShown or false
    result.FrameGenerationPopupShown = tem_table.FrameGenerationPopupShown or false
    result.PresetBeforeCustom = tem_table.PresetBeforeCustom
    result.FrameRateBeforeFG = tem_table.FrameRateBeforeFG
    result.VSyncBeforeFG = tem_table.VSyncBeforeFG
    if tem_table.AAModePrefs then
      result.AAModePrefs = tem_table.AAModePrefs
    else
      result.AAModePrefs = self:_BuildDefaultAAModePrefs()
    end
  end
  if not result.AAModePrefs then
    result.AAModePrefs = self:_BuildDefaultAAModePrefs()
  end
  return result
end

function GraphicsSettingSystem:_BuildDefaultAAModePrefs()
  return {
    [GConst.SS_DLSS] = {},
    [GConst.SS_FSR] = {},
    [GConst.SS_TSR] = {},
    [GConst.SS_XESS] = {}
  }
end

function GraphicsSettingSystem:_EnsureAAModePrefs(mode)
  if not self.AAModePrefs then
    self.AAModePrefs = self:_BuildDefaultAAModePrefs()
    self.SavedGraphicsSetting.AAModePrefs = self.AAModePrefs
  end
  if not self.AAModePrefs[mode] then
    self.AAModePrefs[mode] = {}
  end
  return self.AAModePrefs[mode]
end

function GraphicsSettingSystem:_CalOption_BuildSortedKeys(DefaultOption)
  local graphics_options = {}
  local sorted_graphics_keys = {}
  for k, v in pairs(DefaultOption) do
    if GConst.IsGraphicsSettingID(k) then
      graphics_options[k] = v
      sorted_graphics_keys[#sorted_graphics_keys + 1] = k
    end
  end
  if graphics_options[GraphicsEnum.SceneDetails] == nil then
    graphics_options[GraphicsEnum.SceneDetails] = {
      Default = self:GetDefaultSceneDetailLevel(),
      Option = {
        1,
        1,
        1,
        1,
        1
      }
    }
    table.insert(sorted_graphics_keys, GraphicsEnum.SceneDetails)
  end
  table.sort(sorted_graphics_keys)
  return graphics_options, sorted_graphics_keys
end

function GraphicsSettingSystem:_CalOption_ClampOptionValue(option_item, value, setting_changes, k)
  if option_item.Option ~= nil and nil ~= value then
    local count = #option_item.Option
    if value > count or value < 1 then
      setting_changes[k] = option_item.Default
    else
      option_item.Default = value
    end
  end
end

function GraphicsSettingSystem:_CalOption_CustomFeatureValue(k, option_item, setting_val, is_default_val, default_gc_quality, level_values_applied, change_gc_setting_to_custom, setting_changes)
  if k == GraphicsEnum.SceneDetails then
    if not is_default_val then
      self:_CalOption_ClampOptionValue(option_item, setting_val, setting_changes, k)
    end
    _SP.Logger.LogFormat("[\229\156\186\230\153\175\231\187\134\232\138\130] \233\128\137\233\161\185\232\174\161\231\174\151\229\174\140\230\136\144\239\188\140\228\189\191\231\148\168\233\133\141\232\161\168\233\187\152\232\174\164=%s\239\188\140\231\188\147\229\173\152\229\128\188=%s\239\188\140\230\156\128\231\187\136\229\128\188=%s", tostring(is_default_val), tostring(setting_val), tostring(option_item.Default))
    return change_gc_setting_to_custom
  end
  local gc_levels = self._GCLevelsCache[default_gc_quality]
  local cached = gc_levels and gc_levels[k] or nil
  local custom_setting_val = cached and cached.raw or nil
  if false == level_values_applied and default_gc_quality ~= GConst.QUALITY_CUSTOM and self:CanChangeGCQualityToCustom(k) and false == is_default_val and nil ~= custom_setting_val and custom_setting_val ~= setting_val then
    setting_changes[GraphicsEnum.ImageQuality] = GConst.QUALITY_CUSTOM
    change_gc_setting_to_custom = true
    self.SavedGraphicsSetting.GraphicsQuality = setting_val
    self:_MarkSavedDirty()
  end
  if default_gc_quality == GConst.QUALITY_CUSTOM then
    self:_CalOption_ClampOptionValue(option_item, setting_val, setting_changes, k)
  elseif nil ~= custom_setting_val then
    self:_CalOption_ClampOptionValue(option_item, custom_setting_val, setting_changes, k)
  else
    self:_CalOption_ClampOptionValue(option_item, setting_val, setting_changes, k)
  end
  return change_gc_setting_to_custom
end

function GraphicsSettingSystem:_CalOption_FrameRateVSync_PC(option_item, setting_val, default_gc_quality, setting_changes)
  local disable_vsync_option = false
  if default_gc_quality == self.PreGraphicsQuality and nil ~= setting_val and setting_val ~= self.previous_frame_rate_option and nil ~= setting_val then
    local saved_vsync_on = self.SavedGraphicsSetting.VSyncOn
    if nil == saved_vsync_on then
      saved_vsync_on = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.VSync)
    end
    if nil ~= saved_vsync_on then
      setting_changes[GraphicsEnum.VSync] = saved_vsync_on
      self.SavedGraphicsSetting.VSyncOn = saved_vsync_on
    end
  end
  if nil ~= setting_changes[GraphicsEnum.FrameRate_PC] then
    self.previous_frame_rate_option = setting_changes[GraphicsEnum.FrameRate_PC]
  elseif nil ~= setting_val then
    self.previous_frame_rate_option = setting_val
  else
    self.previous_frame_rate_option = option_item.Default
  end
  return disable_vsync_option
end

function GraphicsSettingSystem:_CalOption_VSync(option_item, setting_val, default_gc_quality, setting_changes, disable_vsync_option)
  local preset_changed = default_gc_quality ~= self.PreGraphicsQuality
  local option_changed = setting_changes[GraphicsEnum.VSync] ~= nil
  if preset_changed then
    if setting_changes[GraphicsEnum.VSync] == nil then
      _SP.Logger.Log("GraphicsSettingSystem:Caloption, the graphics preset has been changed, setting_changes[100103] should not be nil")
    else
      self.SavedGraphicsSetting.VSyncOn = setting_changes[GraphicsEnum.VSync]
      self:_MarkSavedDirty()
    end
  elseif not preset_changed and not option_changed and nil ~= setting_val and setting_val ~= self.previous_vsync_mode then
    self.SavedGraphicsSetting.VSyncOn = setting_val
    self:_MarkSavedDirty()
  end
  if setting_changes[GraphicsEnum.VSync] ~= nil then
    self.previous_vsync_mode = setting_changes[GraphicsEnum.VSync]
  elseif nil ~= setting_val then
    self.previous_vsync_mode = setting_val
  else
    self.previous_vsync_mode = option_item.Default
  end
  if disable_vsync_option then
    option_item.bEnable = 0
    option_item.Default = GConst.VSYNC_OFF
    if setting_changes[GraphicsEnum.VSync] == nil and setting_val ~= GConst.VSYNC_OFF then
      setting_changes[GraphicsEnum.VSync] = GConst.VSYNC_OFF
    end
    self.previous_vsync_mode = GConst.VSYNC_OFF
  end
end

function GraphicsSettingSystem:_ApplyDeviceOptionDefault(feature_id, def_value, options, setting_changes)
  local opt = options and options[feature_id]
  if nil == opt or 0 == opt.bValid then
    return
  end
  if not self:_HasSettingConfig(feature_id) then
    _SP.Logger.LogWarn(string.format("[DeviceDefault] feature %d \230\156\170\230\179\168\229\134\140\229\136\176 C_SettingConfig\239\188\140\229\183\178\232\183\179\232\191\135", feature_id))
    return
  end
  local option_value = def_value + 1
  if nil == opt.Option or option_value < 1 or option_value > #opt.Option then
    _SP.Logger.LogWarn(string.format("[DeviceDefault] feature %d \230\156\186\229\158\139\233\187\152\232\174\164\229\128\188 %d \232\182\138\231\149\140\239\188\136\233\128\137\233\161\185\232\161\168 %s \233\161\185\239\188\137\239\188\140\229\183\178\232\183\179\232\191\135", feature_id, option_value, tostring(opt.Option and #opt.Option)))
    return
  end
  if 0 == opt.Option[option_value] then
    _SP.Logger.LogWarn(string.format("[DeviceDefault] feature %d \230\156\186\229\158\139\233\187\152\232\174\164\229\128\188 %d \230\140\135\229\144\145\232\162\171\231\166\129\231\148\168\231\154\132\230\161\163\228\189\141\239\188\140\229\183\178\232\183\179\232\191\135", feature_id, option_value))
    return
  end
  local cur, is_default_val = _SP.GameSettingSystem:GetSettingValue(feature_id)
  if true ~= is_default_val and nil ~= cur then
    return
  end
  opt.Default = option_value
  if self:_GetEffectivePlatform() == "Android" and not self._PadStateResolved then
    return
  end
  setting_changes[feature_id] = option_value
end

function GraphicsSettingSystem:_CalOption_DeviceOptionDefault(options, setting_changes)
  for feature_id, def_value in pairs(self:_GetDeviceOptionDefaults()) do
    self:_ApplyDeviceOptionDefault(feature_id, def_value, options, setting_changes)
  end
end

function GraphicsSettingSystem:_CalOption_DLSSCheck(options, setting_changes)
  local hw_gated = {
    GConst.SS_DLSS,
    GConst.SS_FSR,
    GConst.SS_XESS
  }
  local sr_opt = options and options[GraphicsEnum.SuperResolutionTechnology]
  for _, ss_mode in ipairs(hw_gated) do
    local mode_rule = self._AAModeRules and self._AAModeRules[ss_mode]
    local sr_rule = mode_rule and mode_rule.SR
    local is_visible = sr_rule and sr_rule.visibleFunc and sr_rule.visibleFunc()
    if not is_visible then
      if sr_opt and sr_opt.Option then
        sr_opt.Option[ss_mode] = 0
      end
      if sr_opt and sr_opt.Default == ss_mode then
        sr_opt.Default = GConst.SS_TSR
      end
      if self.AAMode == ss_mode then
        if sr_opt then
          sr_opt.Default = GConst.SS_TSR
        end
        self.AAMode = GConst.SS_TSR
        if setting_changes then
          setting_changes[GraphicsEnum.SuperResolutionTechnology] = GConst.SS_TSR
        end
      end
    end
  end
end

function GraphicsSettingSystem:_CalOption_ModeFeature(feature_id, rule_key, options, setting_changes)
  local mode = self.AAMode
  local rule = self._AAModeRules and self._AAModeRules[mode]
  if not rule then
    _SP.Logger.LogWarn("GraphicsSettingSystem: AAMode  has no rule in _AAModeRules, skipping %s CalOption", tostring(mode), rule_key)
    return
  end
  local feat_rule = rule[rule_key]
  if not feat_rule then
    return
  end
  local opt = options and options[feature_id]
  if not opt then
    return
  end
  local is_visible = feat_rule.visibleFunc and feat_rule.visibleFunc()
  if not is_visible then
    opt.bValid = 0
    return
  end
  if feat_rule.locked then
    opt.bEnable = 0
    opt.Default = feat_rule.locked_value
    local cur = _SP.GameSettingSystem:GetSettingValue(feature_id)
    if cur and cur ~= feat_rule.locked_value and setting_changes then
      setting_changes[feature_id] = feat_rule.locked_value
    end
  else
    opt.bEnable = 1
    if "SR" ~= rule_key and self.previous_AA_Mode and self.previous_AA_Mode ~= mode then
      local mode_prefs = self.AAModePrefs and self.AAModePrefs[mode]
      local saved = mode_prefs and mode_prefs[rule_key]
      if saved then
        local cur = _SP.GameSettingSystem:GetSettingValue(feature_id)
        if saved ~= cur and setting_changes then
          setting_changes[feature_id] = saved
        end
      end
    end
  end
end

function GraphicsSettingSystem:_CalOption_FrameGeneration(options, setting_changes)
  local opt = options and options[GraphicsEnum.FrameGeneration]
  if not opt then
    return
  end
  opt.bEnable = 1
  if opt.Option then
    opt.Option[GConst.FG_OFF] = 1
  end
  local support_checks = {
    [GConst.FG_DLSS] = function()
      return self:IsDLSSFGSupported()
    end,
    [GConst.FG_FSR] = function()
      return self:IsFSRFGSupported()
    end,
    [GConst.FG_XESS] = function()
      return self:IsXeSSFGSupported()
    end
  }
  for idx, check in pairs(support_checks) do
    if not check() and opt.Option then
      opt.Option[idx] = 0
    end
  end
end

function GraphicsSettingSystem:_GetCalOptionFrameGenerationValue(options, setting_changes)
  local pending = setting_changes and setting_changes[GraphicsEnum.FrameGeneration]
  local fg_opt = options and options[GraphicsEnum.FrameGeneration]
  local current_fg = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGeneration)
  local effective_fg = pending
  local source = "setting_changes"
  if nil == effective_fg and fg_opt and nil ~= fg_opt.Default then
    effective_fg = fg_opt.Default
    source = "option_default"
  elseif nil == effective_fg then
    effective_fg = current_fg
    source = "setting_cache"
  end
  return effective_fg
end

function GraphicsSettingSystem:_CalOption_FrameGenerationRate(options, setting_changes)
  local opt = options and options[GraphicsEnum.FrameGenerationRate]
  local cached_rate = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGenerationRate)
  if not opt then
    return
  end
  local fg_val = self:_GetCalOptionFrameGenerationValue(options, setting_changes)
  local was_running = self._fgRateWasRunning == true
  local running = self:_IsFrameGenerationEnabledForValue(fg_val)
  if not running then
    opt.bValid = 0
    self._fgRateWasRunning = false
    return
  end
  local support = self._FGRateSupport or {}
  local visible_count = 0
  local visible = {}
  for i = GConst.FG_RATE_DYNAMIC, GConst.FG_RATE_6X do
    local is_visible = false
    if self._sessionLoadedFGMode == GConst.FG_DLSS then
      is_visible = true == support[i]
    elseif self._sessionLoadedFGMode == GConst.FG_XESS then
      is_visible = i >= GConst.FG_RATE_2X and i <= GConst.FG_RATE_4X and true == support[i]
    end
    visible[i] = is_visible
    if opt.Option then
      opt.Option[i] = is_visible and 1 or 0
    end
    if is_visible then
      visible_count = visible_count + 1
    end
  end
  if visible_count < 2 then
    opt.bValid = 0
    self._fgRateWasRunning = true
    return
  end
  opt.bValid = 1
  local default_rate = self._sessionLoadedFGMode == GConst.FG_XESS and GConst.FG_RATE_2X or GConst.FG_RATE_DYNAMIC
  if not visible[default_rate] then
    for i = GConst.FG_RATE_DYNAMIC, GConst.FG_RATE_6X do
      if visible[i] then
        default_rate = i
        break
      end
    end
  end
  opt.Default = default_rate
  local cached_rate = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGenerationRate)
  if nil == cached_rate then
    cached_rate = default_rate
  end
  local cached_valid = true == visible[cached_rate]
  if not cached_valid then
    if visible[default_rate] then
      if setting_changes then
        setting_changes[GraphicsEnum.FrameGenerationRate] = default_rate
      end
      opt.Default = default_rate
    else
      opt.bValid = 0
      self._fgRateWasRunning = true
      return
    end
  else
    opt.Default = cached_rate
  end
  local changed_setting_ids = _SP.GameSettingSystem._changedSettingIDLookup or {}
  local source_fg_changed = true == changed_setting_ids[GraphicsEnum.FrameGeneration]
  local source_rate_changed = changed_setting_ids[GraphicsEnum.FrameGenerationRate] == true
  local replay_rate = cached_valid and cached_rate or default_rate
  local replay_has_changes = nil ~= setting_changes
  local replay_rate_unset = replay_has_changes and setting_changes[GraphicsEnum.FrameGenerationRate] == nil
  local replay_valid = 1 == opt.bValid
  local replay_visible = true == visible[replay_rate]
  local should_replay = not was_running and source_fg_changed and not source_rate_changed and replay_valid and replay_visible and replay_rate_unset
  if should_replay then
    setting_changes[GraphicsEnum.FrameGenerationRate] = replay_rate
  end
  self._fgRateWasRunning = true
end

function GraphicsSettingSystem:_CalOption_FG_FrameRateLock(options, setting_changes)
  local fg_opt = options and options[GraphicsEnum.FrameGeneration]
  if not fg_opt then
    return
  end
  local fr_opt = options and options[GraphicsEnum.FrameRate_PC]
  if not fr_opt then
    return
  end
  local vsync_opt = options and options[GraphicsEnum.VSync]
  if not vsync_opt then
    return
  end
  local new_fg_val = self:_GetCalOptionFrameGenerationValue(options, setting_changes)
  local _, is_fg_default = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.FrameGeneration)
  if nil == new_fg_val then
    _SP.Logger.Log("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: new_fg_val=nil, skip (cache not ready)")
    return
  end
  local target_run = self:_IsFrameGenerationEnabledForValue(new_fg_val)
  local saved_before = self.SavedGraphicsSetting.FrameRateBeforeFG
  local saved_vsync_before = self.SavedGraphicsSetting.VSyncBeforeFG or self.SavedGraphicsSetting.VSyncOn
  local will_popup = not is_fg_default and new_fg_val ~= GConst.FG_OFF and not self.SavedGraphicsSetting.FrameGenerationPopupShown and new_fg_val ~= self._sessionLoadedFGMode
  _SP.Logger.Log(string.format("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: new_fg_val=%s, target_run=%s, saved_before=%s, will_popup=%s, setting_val=%s", tostring(new_fg_val), tostring(target_run), tostring(saved_before), tostring(will_popup), tostring(fr_opt.Default)))
  if target_run then
    if nil == saved_before then
      _SP.Logger.Log(string.format("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: OFF->ON save FrameRateBeforeFG=%s, write changes[100101]=%s", tostring(fr_opt.Default), tostring(GConst.FRAME_RATE_UNLIMITED)))
      self.SavedGraphicsSetting.FrameRateBeforeFG = fr_opt.Default
      self.SavedGraphicsSetting.VSyncBeforeFG = vsync_opt.Default
      self:_MarkSavedDirty()
      setting_changes[GraphicsEnum.FrameRate_PC] = GConst.FRAME_RATE_UNLIMITED
      setting_changes[GraphicsEnum.VSync] = GConst.VSYNC_OFF
      fr_opt.Default = GConst.FRAME_RATE_UNLIMITED
      vsync_opt.Default = GConst.VSYNC_OFF
      self.previous_vsync_mode = GConst.VSYNC_OFF
    else
      _SP.Logger.Log(string.format("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: keep ON, ensure Default=%s", tostring(GConst.FRAME_RATE_UNLIMITED)))
      setting_changes[GraphicsEnum.FrameRate_PC] = GConst.FRAME_RATE_UNLIMITED
      setting_changes[GraphicsEnum.VSync] = GConst.VSYNC_OFF
      fr_opt.Default = GConst.FRAME_RATE_UNLIMITED
      vsync_opt.Default = GConst.VSYNC_OFF
      self.previous_vsync_mode = GConst.VSYNC_OFF
    end
    fr_opt.bEnable = 0
    vsync_opt.bEnable = 0
  elseif nil ~= saved_before then
    if will_popup then
      _SP.Logger.Log("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: ON->OFF (popup), no changes, bEnable=0")
      fr_opt.bEnable = 0
      vsync_opt.bEnable = 0
    else
      _SP.Logger.Log(string.format("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: ON->OFF (no popup) restore=%s, write changes[100101]=%s", tostring(saved_before), tostring(saved_before)))
      setting_changes[GraphicsEnum.FrameRate_PC] = saved_before
      setting_changes[GraphicsEnum.VSync] = saved_vsync_before
      fr_opt.Default = saved_before
      vsync_opt.Default = saved_vsync_before
      self.previous_vsync_mode = saved_vsync_before
      vsync_opt.bEnable = 1
      self.SavedGraphicsSetting.FrameRateBeforeFG = nil
      self.SavedGraphicsSetting.VSyncBeforeFG = nil
      self:_MarkSavedDirty()
      fr_opt.bEnable = 1
    end
  else
    _SP.Logger.Log("[FG-FrameRateLock] _CalOption_FG_FrameRateLock: keep OFF, no changes, bEnable=1")
    fr_opt.bEnable = 1
    vsync_opt.bEnable = 1
  end
end

function GraphicsSettingSystem:_CalOption_PS5(DefaultOption, LuaObj, OptionCallback)
  local options = {}
  local setting_changes = {}
  for k, v in pairs(DefaultOption) do
    if GConst.IsGraphicsSettingID(k) then
      local option_item = {}
      _SP.DeepCopyTable(v, option_item)
      if self:IsValidOption(k) then
        local setting_val = _SP.GameSettingSystem:GetSettingValue(k)
        option_item.Default = setting_val or option_item.Default
      else
        option_item.bValid = 0
      end
      options[k] = option_item
    end
  end
  local Changes = _SP.GameSettingSystem:GetEmptySetting()
  Changes.sub_version = GConst.CacheInfo.VERSION
  for k, v in pairs(setting_changes) do
    Changes.setting_list[k] = {value = v}
  end
  self:_ApplySceneDetailLevelForPS5()
  if LuaObj and OptionCallback then
    OptionCallback(LuaObj, _SP.DataManager.DataEnumTypeConfig.ESubSystemType.Graphics, options, Changes)
  end
end

function GraphicsSettingSystem:_ApplySceneDetailLevelForPS5()
  self:_EnsureDataReady()
  local device_setting = self:FindMatchedDeviceSetting()
  if nil == device_setting then
    _SP.Logger.LogWarn("[SceneDetail][PS5] no matched device setting, skip")
    return
  end
  local Level = tonumber(device_setting.Level)
  if nil == Level or Level < 1 or Level > 5 then
    _SP.Logger.LogWarn("[SceneDetail][PS5] invalid Level, ID=%s, Level=%s", tostring(device_setting.ID), tostring(device_setting.Level))
    return
  end
  _SP.Logger.LogFormat("[SceneDetail][PS5] ID=%s Level=%s", tostring(device_setting.ID), tostring(Level))
  _SP.DynamicScaleSystem:UpdateCurrentScaleLevelForPS5(Level)
end

function GraphicsSettingSystem:CalOption(DefaultOption, LuaObj, OptionCallback)
  self:_EnsureDataReady()
  if _SP.GEnv.Platform == "PS5" then
    return self:_CalOption_PS5(DefaultOption, LuaObj, OptionCallback)
  end
  local options = {}
  local setting_changes = {}
  local graphics_options, sorted_graphics_keys = self:_CalOption_BuildSortedKeys(DefaultOption)
  self:_ValidateOptionMappingLength(graphics_options)
  local level_values_applied = false
  local change_gc_setting_to_custom = false
  local current_display_mode = UE.UGameUserSettings.GetGameUserSettings():GetFullscreenMode()
  local default_gc_quality
  local disable_vsync_option = false
  for _, k in ipairs(sorted_graphics_keys) do
    local v = graphics_options[k]
    local option_item = {}
    _SP.DeepCopyTable(v, option_item)
    if k == GraphicsEnum.SceneDetails then
      option_item.Default = self:GetDefaultSceneDetailLevel()
    end
    if self:IsValidOption(k) then
      local setting_val, is_default_val = _SP.GameSettingSystem:GetSettingValue(k)
      if self.CacheVersion ~= GConst.CacheInfo.VERSION and GConst.CacheInfo.CONFLICT_ID[k] then
        setting_val, is_default_val = nil, true
      end
      if k == GraphicsEnum.ImageQuality then
        default_gc_quality, level_values_applied = self:InitGraphicsQualityOption(setting_val, is_default_val, DefaultOption, graphics_options, setting_changes)
        option_item.Default = default_gc_quality
      elseif k == GraphicsEnum.DisplayMode then
        if true == is_default_val and nil ~= current_display_mode then
          setting_changes[GraphicsEnum.DisplayMode] = current_display_mode
        end
      elseif k == GraphicsEnum.Resolution then
        self:RefreshResolutionOption(setting_val, setting_changes, option_item, current_display_mode)
      elseif self:IsCustomFeatureID(k) then
        change_gc_setting_to_custom = self:_CalOption_CustomFeatureValue(k, option_item, setting_val, is_default_val, default_gc_quality, level_values_applied, change_gc_setting_to_custom, setting_changes)
        if k == GraphicsEnum.SuperResolutionTechnology and nil == setting_changes[GraphicsEnum.SuperResolutionTechnology] and nil ~= setting_val then
          self.previous_AA_Mode = self.AAMode
          self.AAMode = setting_val
        end
        if k == GraphicsEnum.VSync then
          self:_CalOption_VSync(option_item, setting_val, default_gc_quality, setting_changes, disable_vsync_option)
        end
        if k == GraphicsEnum.RayTracing and not self.GPUSupportRT then
          option_item.bValid = 0
        end
      else
        option_item.Default = setting_val or option_item.Default
      end
    else
      option_item.bValid = 0
    end
    options[k] = option_item
  end
  self:_CalOption_DLSSCheck(options, setting_changes)
  self:_CalOption_DeviceOptionDefault(options, setting_changes)
  self:_CalOption_ModeFeature(GraphicsEnum.SuperResolution, "SR", options, setting_changes)
  self:_CalOption_FrameGeneration(options, setting_changes)
  self:_CalOption_FrameGenerationRate(options, setting_changes)
  self:_CalOption_FG_FrameRateLock(options, setting_changes)
  local sr_option = options[GraphicsEnum.SuperResolution]
  local display_mode_in_queue = true == (_SP.GameSettingSystem._changedSettingIDLookup or {})[GraphicsEnum.DisplayMode]
  if nil ~= sr_option and 0 ~= sr_option.bValid and display_mode_in_queue then
    local sr_val = setting_changes[GraphicsEnum.SuperResolution] or _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.SuperResolution)
    setting_changes[GraphicsEnum.SuperResolution] = sr_val
    _SP.Logger.Log(string.format("GraphicsSettingSystem: display mode switch, re-apply SuperResolution=%s", tostring(sr_val)))
  end
  if (default_gc_quality == GConst.QUALITY_CUSTOM or change_gc_setting_to_custom) and nil ~= self.PreGraphicsQuality and self.PreGraphicsQuality ~= GConst.QUALITY_CUSTOM then
    self._presetBeforeCustom = self.PreGraphicsQuality
    self.SavedGraphicsSetting.PresetBeforeCustom = self.PreGraphicsQuality
    self:_MarkSavedDirty()
  end
  self.PreGraphicsQuality = default_gc_quality
  if change_gc_setting_to_custom then
    self.PreGraphicsQuality = GConst.QUALITY_CUSTOM
  end
  local Changes = _SP.GameSettingSystem:GetEmptySetting()
  Changes.sub_version = GConst.CacheInfo.VERSION
  for k, v in pairs(setting_changes) do
    Changes.setting_list[k] = {value = v}
  end
  if LuaObj and OptionCallback then
    OptionCallback(LuaObj, _SP.DataManager.DataEnumTypeConfig.ESubSystemType.Graphics, options, Changes)
  end
end

function GraphicsSettingSystem:_OnSettingChanged_PS5(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true ~= v or not GConst.IsGraphicsSettingID(k) then
    else
      local setting_val = _SP.GameSettingSystem:GetSettingValue(k)
      if nil == setting_val then
      elseif k == GraphicsEnum.Color_Brightness then
        self:ProcessBrightness(setting_val)
      elseif k == GraphicsEnum.Color_Saturation then
        self:ProcessSaturation(setting_val)
      elseif k == GraphicsEnum.Color_Contrast then
        self:ProcessContrast(setting_val)
      elseif self:IsValidOption(k) then
        self:ProcessCustomGCSetting(k, setting_val)
      end
    end
  end
end

function GraphicsSettingSystem:_ExpandLinkageAdditions(feature_entries, all_ids)
  local linked_additions = {}
  for id, entry in pairs(feature_entries) do
    if not entry.is_linked and entry.val ~= nil then
      local linked = self.LinkageTriggerLookup[id]
      if linked then
        local expand_val = self:_ResolveLoadOptionValue(id, entry.val)
        for _, lid in ipairs(linked) do
          if not all_ids[lid] then
            if self.LevelSettingFeatureIds[lid] then
              _SP.Logger.LogWarn(string.format("[LinkageTrigger] OnSettingChanged: %d -> %d skipped, target exists in C_GraphicsLevelSetting.FeatureInfo (check the table)", id, lid))
            else
              _SP.Logger.Log(string.format("[LinkageTrigger] OnSettingChanged: %d -> %d, setting_val=%s", id, lid, tostring(expand_val)))
              linked_additions[lid] = {
                val = expand_val,
                is_default = false,
                is_linked = true
              }
              all_ids[lid] = true
            end
          end
        end
      end
    end
  end
  for lid, entry in pairs(linked_additions) do
    feature_entries[lid] = entry
  end
end

function GraphicsSettingSystem:OnSettingChanged(changed_setting_id)
  if self.DisableSetting == true then
    _SP.Logger.Log("GraphicsSettingSystem: Disable apply graphics setting")
    return
  end
  self:_EnsureDataReady()
  self._hasLoadRelevantChange = false
  self._deferredByPopup = false
  if _SP.GEnv.Platform == "PS5" then
    self:_OnSettingChanged_PS5(changed_setting_id)
    self:UpdateCrashGraphicsSettingInfo()
    return
  end
  local feature_entries = {}
  local all_ids = {}
  for k, v in pairs(changed_setting_id) do
    if true == v and GConst.IsGraphicsSettingID(k) then
      local setting_val, is_default = _SP.GameSettingSystem:GetSettingValue(k)
      feature_entries[k] = {
        val = setting_val,
        is_default = is_default,
        is_linked = false
      }
      all_ids[k] = true
    end
  end
  self:_ExpandLinkageAdditions(feature_entries, all_ids)
  local id_list = {}
  for id, _ in pairs(all_ids) do
    table.insert(id_list, id)
  end
  local sorted_table = self:SortByExecOrder(id_list)
  for _, k in pairs(sorted_table) do
    local entry = feature_entries[k]
    local setting_val = entry.val
    if nil ~= setting_val then
      if nil ~= self.LoadFeatureLookup[k] then
        self._hasLoadRelevantChange = true
      end
      if entry.is_linked then
        if self:IsAdvanceFeatureID(k) then
          self:ProcessAdvanceGCSetting(k, setting_val)
        else
          self:ProcessCustomGCSetting(k, setting_val)
        end
      elseif k == GraphicsEnum.ImageQuality then
        if setting_val <= GConst.QUALITY_MAX_PRESET then
          self:ProcessTextureQualitySetting(setting_val)
        end
      elseif k == GraphicsEnum.DisplayMode then
        self:ProcessDisplayMode(k, setting_val)
      elseif k == GraphicsEnum.Resolution then
        self:ProcessResolution(k, setting_val)
        local current_disp_mode = _SP.GameSettingSystem:GetSettingValue(GraphicsEnum.DisplayMode)
        if current_disp_mode == GConst.DISPLAY_WINDOWED then
          self.SavedGraphicsSetting.WindowedResolution = setting_val
          self:_MarkSavedDirty()
        end
      elseif k == GraphicsEnum.Color_Brightness then
        self:ProcessBrightness(setting_val)
      elseif k == GraphicsEnum.Color_Saturation then
        self:ProcessSaturation(setting_val)
      elseif k == GraphicsEnum.Color_Contrast then
        self:ProcessContrast(setting_val)
      elseif k == GraphicsEnum.RayTracing then
        self:_HandleRayTracingSettingChanged(setting_val, entry.is_default)
      elseif self:IsAdvanceFeatureID(k) then
        self:_HandleAdvanceGCSettingChanged(k, setting_val, entry.is_default)
      elseif nil ~= setting_val and entry.is_default ~= nil then
        if false == entry.is_default then
          if self:IsValidFeatureOptionID(k, setting_val) then
            self:ProcessCustomGCSetting(k, setting_val)
          else
            local default_setting_val = _SP.GameSettingSystem:GetSettingDefaultValue(k)
            if nil ~= default_setting_val then
              self:ProcessCustomGCSetting(k, default_setting_val)
            else
              self:ProcessCustomGCSetting(k, 1)
            end
          end
        else
          self:ProcessCustomGCSetting(k, setting_val)
        end
      end
    end
  end
  self:FlushIfDirty()
  if nil ~= self._pendingAAModeSwitch then
    local pending_mode = self._pendingAAModeSwitch
    self._pendingAAModeSwitch = nil
    _SP.Logger.Log(string.format("GraphicsSettingSystem: Executing deferred AAMode switch to %s", tostring(pending_mode)))
    _SP.GameSettingSystem:SetSettingValue(GraphicsEnum.SuperResolutionTechnology, pending_mode)
  end
  self:UpdateCrashGraphicsSettingInfo()
  if self._onEquipmentLoadChangedDelegate then
    self._onEquipmentLoadChangedDelegate:Broadcast(self:GetCurrentLoadInfo())
  end
  self:_TryShowLoadWarningPopup()
  if self.LoadDebugEnabled then
    self:_LogLoadDebug()
  end
  if not self._initialConfigReported then
    self._initialConfigReported = true
    GraphicsTrackUtil.ReportInitialConfig(self:GetDeviceMappingLevel(), self:_GetEffectivePlatform(), self._sessionLoadedFGMode)
  end
end

function GraphicsSettingSystem:SortByExecOrder(feature_ids)
  local sorted_feature_info = {}
  for _, feature_id in pairs(feature_ids) do
    local feature_item = self.FeatureIDs[feature_id]
    if nil ~= feature_item then
      table.insert(sorted_feature_info, {
        Key = feature_id,
        Value = feature_item.ExeOrder
      })
    end
  end
  table.sort(sorted_feature_info, function(a, b)
    if a.Value == b.Value then
      return a.Key < b.Key
    else
      return a.Value < b.Value
    end
  end)
  local result = {}
  for i, v in ipairs(sorted_feature_info) do
    result[i] = v.Key
  end
  return result
end

function GraphicsSettingSystem:_GetPlatformConfigFolder()
  if _SP.GEnv.Platform == "Editor" then
    return "WindowsEditor"
  end
  return "WindowsClient"
end

function GraphicsSettingSystem:_InitSessionLoadedFGMode()
  local dlssg = self:_CheckCVarBool("r.Streamline.DLSSG.Load")
  local fsr = self:_CheckCVarBool("r.FidelityFX.FI.Load")
  local xefg = self:_CheckCVarBool("r.XeFG.Load")
  if dlssg then
    self._sessionLoadedFGMode = GConst.FG_DLSS
  elseif fsr then
    self._sessionLoadedFGMode = GConst.FG_FSR
  elseif xefg then
    self._sessionLoadedFGMode = GConst.FG_XESS
  else
    self._sessionLoadedFGMode = GConst.FG_DLSS
  end
  _SP.Logger.Log(string.format("GraphicsSettingSystem:_InitSessionLoadedFGMode sessionLoadedFGMode=%d (raw DLSSG=%s FSR=%s XeFG=%s)", self._sessionLoadedFGMode, tostring(UE.USPFunctionLibrary.GetCVar_CPP("r.Streamline.DLSSG.Load")), tostring(UE.USPFunctionLibrary.GetCVar_CPP("r.FidelityFX.FI.Load")), tostring(UE.USPFunctionLibrary.GetCVar_CPP("r.XeFG.Load"))))
end

function GraphicsSettingSystem:_InitSessionRayTracingState()
  local platform_folder = self:_GetPlatformConfigFolder()
  local ini_val = UE.USPFunctionLibrary.GetIniConfig("Config/" .. platform_folder .. "/GameUserSettings.ini", "RayTracing", "r.RayTracing.EnableInGame", _SP.PathUtil.DirectoryType.Saved)
  self._sessionRTActive = "True" == ini_val
  _SP.Logger.Log(string.format("GraphicsSettingSystem:_InitSessionRayTracingState sessionRTActive=%s (ini=%s)", tostring(self._sessionRTActive), tostring(ini_val)))
end

function GraphicsSettingSystem:WriteRayTracingToIni()
  local rt_enabled = self.SavedGraphicsSetting and self.SavedGraphicsSetting.RayTracingEnabled or false
  local value_str = rt_enabled and "True" or "False"
  UE.USPFunctionLibrary.WriteGameUserSettingsIniValue_CPP("RayTracing", "r.RayTracing.EnableInGame", value_str)
  _SP.Logger.Log(string.format("GraphicsSettingSystem:WriteRayTracingToIni RayTracingEnabled=%s", value_str))
end

function GraphicsSettingSystem:_ShowGraphicsPopup(confirmCb, cancelCb)
  local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local popupSystem = currentModule and currentModule.SubModules and currentModule.SubModules.Popup and currentModule.SubModules.Popup:GetSubModuleSystem("PopupSystem")
  if not popupSystem then
    if confirmCb then
      confirmCb()
    end
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010300313)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010300314)
  args.ConfirmDescId = 1010300233
  args.CancelDescId = 1010300232
  args.isNotShowClose = true
  args.confirmCallBack = confirmCb
  args.cancelCallBack = cancelCb
  args.closeCallBack = cancelCb
  popupSystem:OnOpenDialog(args)
end

function GraphicsSettingSystem:WriteFrameGenerationStartupConfig()
  local fg_mode = self.SavedGraphicsSetting and self.SavedGraphicsSetting.FGMode or GConst.FG_OFF
  local fg_cvars = {
    ["r.Streamline.DLSSG.Load"] = 1,
    ["r.FidelityFX.FI.Load"] = 0,
    ["r.XeFG.Load"] = 0
  }
  if fg_mode == GConst.FG_DLSS then
    fg_cvars["r.Streamline.DLSSG.Load"] = 1
  elseif fg_mode == GConst.FG_FSR then
    fg_cvars["r.FidelityFX.FI.Load"] = 1
    fg_cvars["r.Streamline.DLSSG.Load"] = 0
  elseif fg_mode == GConst.FG_XESS then
    fg_cvars["r.XeFG.Load"] = 1
    fg_cvars["r.Streamline.DLSSG.Load"] = 0
  end
  local ini_content = "[/Script/Engine.RendererSettings]\n"
  for cvar, value in pairs(fg_cvars) do
    ini_content = ini_content .. cvar .. "=" .. tostring(value) .. "\n"
  end
  local platform_folder = self:_GetPlatformConfigFolder()
  local path = "Config/" .. platform_folder .. "/Engine.ini"
  local success = _SP.LoadManager:SaveStringToFile(path, ini_content, _SP.PathUtil.DirectoryType.Saved)
  if success then
    _SP.Logger.Log(string.format("GraphicsSettingSystem:WriteFrameGenerationStartupConfig wrote to %s, FGMode=%d", path, fg_mode))
  else
    _SP.Logger.LogError(string.format("GraphicsSettingSystem:WriteFrameGenerationStartupConfig failed to write to %s", path))
  end
  return success
end

function GraphicsSettingSystem:GetPreGraphicsQuality()
  return self.PreGraphicsQuality
end

function GraphicsSettingSystem:GetPresetBeforeCustom()
  return self._presetBeforeCustom
end

return GraphicsSettingSystem
