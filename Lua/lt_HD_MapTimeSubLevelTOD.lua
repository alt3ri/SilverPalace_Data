local lt_HD_MapTimeSubLevelTOD = {}
lt_HD_MapTimeSubLevelTOD.__index = lt_HD_MapTimeSubLevelTOD

function lt_HD_MapTimeSubLevelTOD:New(Owner)
  return setmetatable({
    Owner = Owner,
    Applied = false,
    SelectedConfig = nil,
    PendingApply = false,
    CoreTickHandle = nil,
    RegisterHandle_InitRegionLoaded = nil,
    RegisterHandle_TODConfigLoadFinish = nil,
    PendingTODPresetID = nil,
    InvalidRowWarned = {}
  }, lt_HD_MapTimeSubLevelTOD)
end

function lt_HD_MapTimeSubLevelTOD:Initialize()
  self.RegisterHandle_InitRegionLoaded = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSubLevelInitRegionLoaded, self, self.OnSubLevelInitRegionLoaded)
  self.RegisterHandle_TODConfigLoadFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTODSystemConfigLoadFinish, self, self.OnTODSystemConfigLoadFinish)
end

function lt_HD_MapTimeSubLevelTOD:OnSubLevelInitRegionLoaded()
  self:RequestApply()
end

function lt_HD_MapTimeSubLevelTOD:RequestApply()
  if self.SelectedConfig == nil or self.Applied or nil ~= self.CoreTickHandle then
    return
  end
  self.PendingApply = true
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function lt_HD_MapTimeSubLevelTOD:OnCoreTick()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.PendingApply ~= true or nil == self.SelectedConfig or self.Applied then
    return
  end
  self.PendingApply = false
  self.Applied = true
  local Config = self.SelectedConfig
  self:ApplySubLevels(Config)
  self:ApplyTOD(Config)
end

function lt_HD_MapTimeSubLevelTOD:UnInitialize()
  if self.RegisterHandle_InitRegionLoaded ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_InitRegionLoaded)
    self.RegisterHandle_InitRegionLoaded = nil
  end
  if nil ~= self.RegisterHandle_TODConfigLoadFinish then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RegisterHandle_TODConfigLoadFinish)
    self.RegisterHandle_TODConfigLoadFinish = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.Applied = false
  self.SelectedConfig = nil
  self.PendingApply = false
  self.PendingTODPresetID = nil
end

function lt_HD_MapTimeSubLevelTOD:SelectForCurrentMap(MapID)
  MapID = tonumber(MapID) or 0
  if MapID <= 0 then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectForCurrentMap  MapID \230\151\160\230\149\136\239\188\140\232\183\179\232\191\135\230\140\137\230\151\182\233\151\180\230\174\181\228\184\142\229\164\169\230\176\148\233\133\141\231\189\174\229\173\144\229\133\179\229\141\161\228\184\142 TOD\239\188\140MapID=" .. tostring(MapID))
    return nil
  end
  if self.SelectedConfig ~= nil and self.SelectedConfig.MapID == MapID then
    return self.SelectedConfig
  end
  local GameBigWorldTime = self.Owner:GetOtherSubModule("GameBigWorldTime")
  local TimePeriod = GameBigWorldTime and GameBigWorldTime:GetCurrentGameTimePeriod() or nil
  local WeatherPeriod = GameBigWorldTime and GameBigWorldTime:GetCurrentGameWeather() or nil
  self.SelectedConfig = self:SelectConfig(MapID, TimePeriod, WeatherPeriod)
  self.Applied = false
  self.PendingApply = false
  self.PendingTODPresetID = nil
  self:RequestApply()
  return self.SelectedConfig
end

function lt_HD_MapTimeSubLevelTOD:SelectConfig(MapID, TimePeriod, WeatherPeriod)
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTimeSubLevelTODData)
  if nil == ConfigTable then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  C_MapTimeSubLevelTODData \230\156\170\229\138\160\232\189\189\239\188\140MapID=" .. tostring(MapID))
    return nil
  end
  local RowsByPeriodAndWeather = {}
  local DefaultRowsByWeather = {}
  local RowCount = 0
  for _, Row in pairs(ConfigTable) do
    if Row.MapID == MapID then
      RowCount = RowCount + 1
      local MissingFields = {}
      if nil == Row.TimePeriod then
        MissingFields[#MissingFields + 1] = "TimePeriod"
      end
      if nil == Row.WeatherPeriod then
        MissingFields[#MissingFields + 1] = "WeatherPeriod"
      end
      if #MissingFields > 0 then
        local WarnKey = tostring(MapID) .. "_" .. tostring(Row.ID)
        if self.InvalidRowWarned[WarnKey] ~= true then
          self.InvalidRowWarned[WarnKey] = true
          _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \233\133\141\231\189\174\232\161\140\231\188\186\229\176\145\230\151\182\233\151\180\230\174\181\230\136\150\229\164\169\230\176\148\239\188\140\229\183\178\232\183\179\232\191\135\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140ID=" .. tostring(Row.ID) .. "\239\188\140\231\188\186\229\176\145\229\173\151\230\174\181=" .. table.concat(MissingFields, ","))
        end
      else
        local RowsByWeather = RowsByPeriodAndWeather[Row.TimePeriod]
        if nil == RowsByWeather then
          RowsByWeather = {}
          RowsByPeriodAndWeather[Row.TimePeriod] = RowsByWeather
        end
        if nil ~= RowsByWeather[Row.WeatherPeriod] then
          _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \229\144\140\228\184\128\230\151\182\233\151\180\230\174\181\228\184\142\229\164\169\230\176\148\233\135\141\229\164\141\233\133\141\231\189\174\239\188\140\229\143\150\231\172\172\228\184\128\230\157\161\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140TimePeriod=" .. tostring(Row.TimePeriod) .. "\239\188\140WeatherPeriod=" .. tostring(Row.WeatherPeriod) .. "\239\188\140ID=" .. tostring(Row.ID) .. "\239\188\140\229\183\178\233\128\137 ID=" .. tostring(RowsByWeather[Row.WeatherPeriod].ID))
        else
          RowsByWeather[Row.WeatherPeriod] = Row
        end
        if true == Row.bDefault then
          if nil ~= DefaultRowsByWeather[Row.WeatherPeriod] then
            _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \229\144\140\228\184\128\229\156\176\229\155\190\228\184\142\229\164\169\230\176\148\229\173\152\229\156\168\229\164\154\228\184\170 bDefault\239\188\140\229\143\150\231\172\172\228\184\128\230\157\161\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140WeatherPeriod=" .. tostring(Row.WeatherPeriod) .. "\239\188\140ID=" .. tostring(Row.ID) .. "\239\188\140\229\183\178\233\128\137 ID=" .. tostring(DefaultRowsByWeather[Row.WeatherPeriod].ID))
          else
            DefaultRowsByWeather[Row.WeatherPeriod] = Row
          end
        end
      end
    end
  end
  if 0 == RowCount then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \232\161\168\228\184\173\230\178\161\230\156\137\232\175\165\229\156\176\229\155\190\231\154\132\233\133\141\231\189\174\239\188\140MapID=" .. tostring(MapID))
    return nil
  end
  if nil == TimePeriod or nil == WeatherPeriod then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \229\189\147\229\137\141\230\151\182\233\151\180\230\174\181\230\136\150\229\164\169\230\176\148\231\188\186\229\164\177\239\188\140\230\151\160\230\179\149\229\174\154\228\189\141\233\133\141\231\189\174\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140TimePeriod=" .. tostring(TimePeriod) .. "\239\188\140WeatherPeriod=" .. tostring(WeatherPeriod))
    return nil
  end
  local PeriodRows = RowsByPeriodAndWeather[TimePeriod]
  local SelectedRow = nil ~= PeriodRows and PeriodRows[WeatherPeriod] or nil
  if nil == SelectedRow then
    SelectedRow = DefaultRowsByWeather[WeatherPeriod]
  end
  if nil == SelectedRow then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \229\189\147\229\137\141\230\151\182\233\151\180\230\174\181\228\184\142\229\164\169\230\176\148\230\151\160\233\133\141\231\189\174\228\184\148\230\151\160 bDefault\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140TimePeriod=" .. tostring(TimePeriod) .. "\239\188\140WeatherPeriod=" .. tostring(WeatherPeriod))
    return nil
  end
  local SubLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DungeonSubLevelsData)
  local SubLevelIDs = {}
  for _, SubLevelID in ipairs(SelectedRow.SubLevelIDs or {}) do
    if nil == SubLevelTable or nil == SubLevelTable[SubLevelID] then
      _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  SubLevelID \229\156\168 C_DungeonSubLevelsData \228\184\173\228\184\141\229\173\152\229\156\168\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140ID=" .. tostring(SelectedRow.ID) .. "\239\188\140SubLevelID=" .. tostring(SubLevelID))
    else
      SubLevelIDs[#SubLevelIDs + 1] = SubLevelID
    end
  end
  _SP.Logger.Log("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>SelectConfig  \233\128\137\228\184\173\233\133\141\231\189\174\239\188\140MapID=" .. tostring(MapID) .. "\239\188\140TimePeriod=" .. tostring(SelectedRow.TimePeriod) .. "\239\188\140\229\189\147\229\137\141\229\164\169\230\176\148=" .. tostring(WeatherPeriod) .. "\239\188\140\232\161\140\229\164\169\230\176\148=" .. tostring(SelectedRow.WeatherPeriod) .. "\239\188\140TODPresetID=" .. tostring(SelectedRow.TODPresetID))
  return {
    ID = SelectedRow.ID,
    MapID = MapID,
    TimePeriod = SelectedRow.TimePeriod,
    WeatherPeriod = SelectedRow.WeatherPeriod,
    SubLevelIDs = SubLevelIDs,
    TODPresetID = SelectedRow.TODPresetID
  }
end

function lt_HD_MapTimeSubLevelTOD:ApplySubLevels(Config)
  local SubLevelStreaming = self.Owner:GetOtherSubModule("SubLevelStreaming")
  if nil == SubLevelStreaming then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>ApplySubLevels  SubLevelStreaming \231\188\186\229\164\177\239\188\140MapID=" .. tostring(Config.MapID))
    return
  end
  for _, SubLevelID in ipairs(Config.SubLevelIDs) do
    SubLevelStreaming:RequestLoadSubLevel(SubLevelID)
    SubLevelStreaming:RequestActiveSubLevel(SubLevelID)
  end
end

function lt_HD_MapTimeSubLevelTOD:ApplyTOD(Config)
  local PresetID = tonumber(Config.TODPresetID)
  if nil == PresetID or PresetID <= 0 then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>ApplyTOD  TODPresetID \230\151\160\230\149\136\239\188\140\232\183\179\232\191\135\229\186\148\231\148\168\239\188\140ID=" .. tostring(Config.ID) .. "\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140TODPresetID=" .. tostring(Config.TODPresetID))
    return
  end
  local TODModule = self.Owner:GetOtherSubModule("TODModule")
  if nil == TODModule then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>ApplyTOD  TODModule \231\188\186\229\164\177\239\188\140\230\151\160\230\179\149\229\136\135\230\141\162 TOD\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140TODPresetID=" .. tostring(PresetID))
    return
  end
  local TODSystem = nil ~= TODModule.SubSystems and TODModule.SubSystems.TODSystem or nil
  if nil ~= TODSystem and TODSystem.TODPresetID == PresetID then
    return
  end
  self.PendingTODPresetID = PresetID
  self:PreloadAndSetTOD(TODModule, Config, PresetID)
end

function lt_HD_MapTimeSubLevelTOD:PreloadAndSetTOD(TODModule, Config, PresetID)
  TODModule:PreloadTODByPreset(PresetID, function()
    TODModule:SetTODByPreset(PresetID)
    if self.PendingTODPresetID == PresetID then
      self.PendingTODPresetID = nil
    end
    local TODSystem = nil ~= TODModule.SubSystems and TODModule.SubSystems.TODSystem or nil
    local AppliedPresetID = nil ~= TODSystem and TODSystem.TODPresetID or nil
    if AppliedPresetID == PresetID then
      _SP.Logger.Log("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>ApplyTOD  \229\186\148\231\148\168\229\174\140\230\136\144\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140TimePeriod=" .. tostring(Config.TimePeriod) .. "\239\188\140\232\161\140\229\164\169\230\176\148=" .. tostring(Config.WeatherPeriod) .. "\239\188\140TODPresetID=" .. tostring(PresetID))
    else
      _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>ApplyTOD  \229\186\148\231\148\168\229\164\177\232\180\165\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140\230\156\159\230\156\155 TODPresetID=" .. tostring(PresetID) .. "\239\188\140\229\189\147\229\137\141\231\148\159\230\149\136 PresetID=" .. tostring(AppliedPresetID))
    end
  end)
end

function lt_HD_MapTimeSubLevelTOD:OnTODSystemConfigLoadFinish()
  local PresetID = self.PendingTODPresetID
  if nil == PresetID then
    return
  end
  local Config = self.SelectedConfig
  if nil == Config or tonumber(Config.TODPresetID) ~= PresetID then
    self.PendingTODPresetID = nil
    return
  end
  local TODModule = self.Owner:GetOtherSubModule("TODModule")
  if nil == TODModule then
    _SP.Logger.LogWarn("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>OnTODSystemConfigLoadFinish  TODModule \231\188\186\229\164\177\239\188\140\230\151\160\230\179\149\229\136\135\230\141\162 TOD\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140TODPresetID=" .. tostring(PresetID))
    self.PendingTODPresetID = nil
    return
  end
  _SP.Logger.Log("[MapTimeSubLevelTOD] lt_HD_MapTimeSubLevelTOD=>OnTODSystemConfigLoadFinish  TOD \233\133\141\231\189\174\229\176\177\231\187\170\239\188\140\232\161\165\229\143\145\229\136\135\230\141\162\239\188\140MapID=" .. tostring(Config.MapID) .. "\239\188\140TODPresetID=" .. tostring(PresetID))
  self:PreloadAndSetTOD(TODModule, Config, PresetID)
end

return lt_HD_MapTimeSubLevelTOD
