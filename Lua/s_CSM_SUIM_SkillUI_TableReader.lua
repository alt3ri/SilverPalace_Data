local s_CSM_SUIM_SkillUI_TableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UMG_TYPE_MAP = {
  UMG_SkillBar = {
    WidgetNamePrefix = "UMG_SkillP",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    ZOrder = -1
  },
  UMG_Crosshair = {
    WidgetNamePrefix = "UMG_Crosshair",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0
  },
  UMG_ExtraEffect = {
    WidgetNamePrefix = "UMG_SkillEx",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    ZOrder = 1
  },
  UMG_LockMark = {
    WidgetNamePrefix = "UMG_LockMark",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    ZOrder = 2
  },
  UMG_UltimateCustom = {
    WidgetNamePrefix = "UMG_UltimateCustom",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    ZOrder = 0
  },
  UMG_SkillCues = {
    WidgetNamePrefix = "UMG_SkillCues",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    ZOrder = 0
  }
}

function s_CSM_SUIM_SkillUI_TableReader:BuildWidgetList(systemName, umgIDList)
  if not umgIDList then
    return {}
  end
  local widgetList = {}
  local basePath = string.format(self.UE_BASE .. "%s/", systemName)
  local controllerPath = string.format(self.LUA_BASE, systemName)
  for _, id in pairs(umgIDList) do
    local info = self.UMGInfoCache[id]
    if info then
      local umgName = info.UMGName
      local widgetPathName = info.WidgetPathName
      local typeInfo = UMG_TYPE_MAP[umgName]
      if typeInfo then
        local widgetName = typeInfo.WidgetNamePrefix .. systemName
        local assetName = string.format("UMG_%s_%s.UMG_%s_%s_C", systemName, widgetPathName, systemName, widgetPathName)
        local widgetPath = basePath .. assetName
        local luaFile = controllerPath .. string.format("c_UMG_%s_%s_V2", systemName, info.LuaPathName)
        widgetList[umgName] = {
          WidgetName = widgetName,
          WindowLayer = typeInfo.WindowLayer,
          WidgetPath = widgetPath,
          ZOrder = typeInfo.ZOrder,
          LuaFile = luaFile,
          bBindingDebug = true
        }
      end
    end
  end
  return widgetList
end

function s_CSM_SUIM_SkillUI_TableReader:OnConstruct()
  self.ConfigByCharID = {}
  self.ConfigBySystemName = {}
  self.WidgetListCache = {}
  self.UMGInfoCache = {}
  self.ShowWorldState = {}
  self.UE_BASE = self.ParentSubModule.SubModuleConfig.UE_BASE
  self.LUA_BASE = self.ParentSubModule.SubModuleConfig.LUA_BASE
end

function s_CSM_SUIM_SkillUI_TableReader:OnInitialize()
  self:BuildCache()
end

function s_CSM_SUIM_SkillUI_TableReader:OnUnInitialize()
  self.ConfigByCharID = nil
  self.ConfigBySystemName = nil
  self.WidgetListCache = nil
  self.UMGInfoCache = nil
end

function s_CSM_SUIM_SkillUI_TableReader:BuildCache()
  self.ShowWorldState = {}
  self.UMGInfoCache = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_UMG_ListConfigTable)
  local WorldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIWorldStateTable)
  for _, WorldStateStr in pairs(WorldTable) do
    for _, WorldStateList in pairs(WorldStateStr.WorldStateList) do
      local WorldState = UE.EWorldState[WorldStateList]
      if WorldState then
        self.ShowWorldState[WorldState] = true
      end
    end
  end
  local configTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIConfigTable)
  if not configTable then
    _SP.Logger.LogCfgError("C_SkillUIConfigTable", nil, nil, "s_CSM_SUIM_SkillUI_TableReader: C_SkillUITable not found")
    return
  end
  for _, row in pairs(configTable) do
    self.ConfigByCharID[row.CharacterID] = row
    self.ConfigBySystemName[row.SystemName] = row
  end
  local bNeedSkillCues = self:IsSkillCuesNeeded()
  for sysName, row in pairs(self.ConfigBySystemName) do
    local WidgetList = self:BuildWidgetList(sysName, row.UMG_List)
    if not bNeedSkillCues then
      WidgetList.UMG_SkillCues = nil
    end
    self.WidgetListCache[sysName] = WidgetList
  end
end

function s_CSM_SUIM_SkillUI_TableReader:IsSkillCuesNeeded()
  local bIsWantedPoster = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
  return not bIsWantedPoster
end

function s_CSM_SUIM_SkillUI_TableReader:GetConfigByCharID(characterID)
  return self.ConfigByCharID[characterID]
end

function s_CSM_SUIM_SkillUI_TableReader:GetConfigBySystemName(systemName)
  return self.ConfigBySystemName[systemName]
end

function s_CSM_SUIM_SkillUI_TableReader:GetWidgetList(systemName)
  if self.WidgetListCache[systemName] then
    return self.WidgetListCache[systemName]
  else
    local defaultSystemName = self:GetDefaultSystemName()
    return self.WidgetListCache[defaultSystemName] or {}
  end
end

function s_CSM_SUIM_SkillUI_TableReader:GetSystemNameByCharID(characterID)
  local row = self.ConfigByCharID[characterID]
  return row and row.SystemName or nil
end

function s_CSM_SUIM_SkillUI_TableReader:GetDefaultSystemName()
  local row = self.ConfigByCharID[0]
  return row and row.SystemName or "Default"
end

function s_CSM_SUIM_SkillUI_TableReader:GetShowWorldState()
  return self.ShowWorldState or {}
end

return s_CSM_SUIM_SkillUI_TableReader
