local s_CSM_GM_GMSpotLightSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_GMSpotLightSystem:OnConstruct()
  self.PendingSpotLightID = nil
  self.PendingSpotLightGroupName = nil
  self.SwitchModuleGroupHandle = nil
  self.SwitchModuleGroupDelegate = nil
  self.bSpotLightSwitchIssued = false
end

function s_CSM_GM_GMSpotLightSystem:CreateSpotLight(SpotLightID)
  SpotLightID = tonumber(SpotLightID)
  if nil == SpotLightID or SpotLightID <= 0 then
    _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:CreateSpotLight, invalid SpotLightID=%s", tostring(SpotLightID))
    return false
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentModule then
    _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:CreateSpotLight, CurrentModule is nil")
    return false
  end
  local SpotLightConfig = CurrentModule:FindSubModuleConfig("SpotLight")
  if nil == SpotLightConfig then
    self:ResetSpotLightGroupSwitch()
    self.PendingSpotLightID = nil
    _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:CreateSpotLight, SpotLight is not registered in current MainModule")
    return false
  end
  if nil ~= self.SwitchModuleGroupHandle and self.SwitchModuleGroupDelegate ~= CurrentModule.OnSwitchModuleGroupOverDelegate and not self:UnregisterSwitchModuleGroupCallback() then
    return false
  end
  self.PendingSpotLightID = SpotLightID
  local GroupName = SpotLightConfig.SubModuleGroup or "Default"
  local SpotLightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotLightModule and ("Default" == GroupName or SpotLightModule:GetBIsActive()) then
    self:ResetSpotLightGroupSwitch()
    local bAccepted = self:AddPendingSpotLight(SpotLightModule)
    if not bAccepted then
      self.PendingSpotLightID = nil
    end
    return bAccepted
  end
  if "Default" == GroupName then
    self:ResetSpotLightGroupSwitch()
    self.PendingSpotLightID = nil
    _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:CreateSpotLight, default SpotLight module is unavailable")
    return false
  end
  self.PendingSpotLightGroupName = GroupName
  if nil == self.SwitchModuleGroupHandle then
    self.bSpotLightSwitchIssued = false
    self.SwitchModuleGroupDelegate = CurrentModule.OnSwitchModuleGroupOverDelegate
    self.SwitchModuleGroupHandle = self.SwitchModuleGroupDelegate:Register(self, self.OnSwitchModuleGroupOver)
  end
  self:TryStartSpotLightGroupSwitch()
  return true
end

function s_CSM_GM_GMSpotLightSystem:OnSwitchModuleGroupOver(ActiveModuleList)
  local GroupName = self.PendingSpotLightGroupName
  if nil == GroupName then
    self:ResetSpotLightGroupSwitch()
    return
  end
  local SpotLightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotLightModule and SpotLightModule:GetBIsActive() then
    self:ResetSpotLightGroupSwitch()
    if not self:AddPendingSpotLight(SpotLightModule) then
      self.PendingSpotLightID = nil
      _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:OnSwitchModuleGroupOver, AddSpotLight failed")
    end
    return
  end
  local bTargetSwitchFinished = false
  for _, ActiveGroupName in ipairs(ActiveModuleList or {}) do
    if ActiveGroupName == GroupName then
      bTargetSwitchFinished = true
      break
    end
  end
  if not bTargetSwitchFinished then
    self:TryStartSpotLightGroupSwitch()
    return
  end
  self:ResetSpotLightGroupSwitch()
  self.PendingSpotLightID = nil
  _SP.Logger.LogWarn("[GMSpotLight] s_CSM_GM_GMSpotLightSystem:OnSwitchModuleGroupOver, SpotLight activation failed, GroupName=%s", tostring(GroupName))
end

function s_CSM_GM_GMSpotLightSystem:AddPendingSpotLight(SpotLightModule)
  local SpotLightID = self.PendingSpotLightID
  if nil == SpotLightID then
    return false
  end
  local Key = SpotLightModule.SubModuleConfig.SpotLightKey.GM
  SpotLightModule:RemoveSpotLight(Key)
  local bAccepted = SpotLightModule:AddSpotLight(Key, SpotLightID)
  if bAccepted and self.PendingSpotLightID == SpotLightID then
    self.PendingSpotLightID = nil
  end
  return bAccepted
end

function s_CSM_GM_GMSpotLightSystem:TryStartSpotLightGroupSwitch()
  if self.bSpotLightSwitchIssued or self.PendingSpotLightGroupName == nil then
    return
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  if nil == CurrentModule or nil ~= CurrentModule.CurrentSubModuleGroupSwitcher then
    return
  end
  self.bSpotLightSwitchIssued = true
  _SP.ModuleManager:StartSwitchSubModuleGroup({
    self.PendingSpotLightGroupName
  })
end

function s_CSM_GM_GMSpotLightSystem:ResetSpotLightGroupSwitch()
  local released = self:UnregisterSwitchModuleGroupCallback()
  self.PendingSpotLightGroupName = nil
  self.bSpotLightSwitchIssued = false
  return released
end

function s_CSM_GM_GMSpotLightSystem:UnregisterSwitchModuleGroupCallback()
  if self.SwitchModuleGroupHandle == nil then
    self.SwitchModuleGroupDelegate = nil
    return true
  end
  local Delegate = self.SwitchModuleGroupDelegate
  local ok, result = false, "registration delegate is unavailable"
  if Delegate then
    ok, result = pcall(Delegate.UnRegister, Delegate, self.SwitchModuleGroupHandle)
  end
  if ok and false ~= result then
    self.SwitchModuleGroupHandle = nil
    self.SwitchModuleGroupDelegate = nil
    return true
  end
  _SP.Logger.LogWarn("[GMSpotLight] failed to release group switch delegate: %s", tostring(result))
  return false
end

function s_CSM_GM_GMSpotLightSystem:OnInitialize()
end

function s_CSM_GM_GMSpotLightSystem:OnInitializeNetworkData()
end

function s_CSM_GM_GMSpotLightSystem:OnUnInitialize()
  self:ResetSpotLightGroupSwitch()
  local SpotLightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotLightModule then
    SpotLightModule:RemoveSpotLight(SpotLightModule.SubModuleConfig.SpotLightKey.GM)
  end
  self.PendingSpotLightID = nil
end

return s_CSM_GM_GMSpotLightSystem
