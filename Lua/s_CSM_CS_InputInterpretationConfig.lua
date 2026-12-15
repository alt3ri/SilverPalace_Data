local s_CSM_CS_InputInterpretationConfig = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CS_InputInterpretationConfig:OnInitialize()
  self.PostureInputBehaviorSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
  self.bHasModuleOverride = false
  if self.PostureInputBehaviorSystem == nil then
    _SP.Logger.LogWarn("s_CSM_CS_InputInterpretationConfig:OnInitialize PostureInputBehaviorSystem is nil")
    return
  end
  self.PostureInputBehaviorSystem:ClearModuleInputInterpretationConfigOverride()
  local TableType = _SP.DataManager.DBConfig.TableType.C_PlayerControlConfig
  local ModuleType = self.MainModuleConfig and self.MainModuleConfig.ModuleType
  local Row = nil ~= ModuleType and _SP.DataManager:GetTableRowByID(TableType, ModuleType) or nil
  local ConfigPath = Row and Row.ConfigPath
  if type(ConfigPath) ~= "string" or "" == ConfigPath then
    _SP.Logger.LogFormat("s_CSM_CS_InputInterpretationConfig:OnInitialize no module layer for ModuleType=%s", tostring(ModuleType))
    return
  end
  local bLoaded = self.PostureInputBehaviorSystem:SetModuleInputInterpretationConfigPath(ConfigPath)
  self.bHasModuleOverride = true == bLoaded
  if not self.bHasModuleOverride then
    _SP.Logger.LogWarn("s_CSM_CS_InputInterpretationConfig:OnInitialize module layer load failed, default config remains active: %s", ConfigPath)
  end
end

function s_CSM_CS_InputInterpretationConfig:OnUnInitialize()
  if self.PostureInputBehaviorSystem ~= nil then
    self.PostureInputBehaviorSystem:ClearModuleInputInterpretationConfigOverride()
  end
  self.PostureInputBehaviorSystem = nil
  self.bHasModuleOverride = false
end

return s_CSM_CS_InputInterpretationConfig
