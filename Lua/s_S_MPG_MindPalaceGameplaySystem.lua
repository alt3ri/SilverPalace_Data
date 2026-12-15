local s_S_MPG_MindPalaceGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_S_MPG_MindPalaceGameplaySystem:OnConstruct()
  self.bUninitialized = false
  self.WaitingListHandle = nil
  self.GlobalConfigPath = _SP.DataManager.DBConfig.TableType.C_MindPalaceGlobalConfig
  self.bSpotLightRequestIssued = false
  self.bSpotLightFinished = false
end

function s_S_MPG_MindPalaceGameplaySystem:OnInitialize(WaitingList)
  if self.WaitingListHandle ~= nil or self.bSpotLightFinished then
    return
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("MindPalaceGameplaySystem")
  _SP.DataManager:LoadTable(self.GlobalConfigPath, self, self.OnGlobalConfigLoaded)
end

function s_S_MPG_MindPalaceGameplaySystem:OnGlobalConfigLoaded()
  if self.bUninitialized then
    return
  end
  local GlobalConfigTable = _SP.DataManager:GetTable(self.GlobalConfigPath)
  local GlobalConfig = nil ~= GlobalConfigTable and GlobalConfigTable[1] or nil
  self:CreateSpotLight(nil ~= GlobalConfig and GlobalConfig.SpotLightID or nil)
end

function s_S_MPG_MindPalaceGameplaySystem:CreateSpotLight(SpotLightID)
  if self.bSpotLightRequestIssued or self.bSpotLightFinished then
    return
  end
  local SpotLightModule = self.ParentSubModule.MainModule:GetSubModule("SpotLight")
  local Key = nil ~= SpotLightModule and SpotLightModule.SubModuleConfig.SpotLightKey.StoryMindPalace or nil
  if nil == SpotLightModule or nil == Key then
    _SP.Logger.LogWarn("[StoryMindPalace] s_S_MPG_MindPalaceGameplaySystem:CreateSpotLight, SpotLight module or Key is invalid")
    self:OnSpotLightFinish(Key, false)
    return
  end
  self.bSpotLightRequestIssued = true
  if not SpotLightModule:AddSpotLight(Key, SpotLightID, self, self.OnSpotLightFinish) then
    self:OnSpotLightFinish(Key, false)
  end
end

function s_S_MPG_MindPalaceGameplaySystem:OnSpotLightFinish(Key, bSuccess)
  if self.bUninitialized or self.bSpotLightFinished then
    return
  end
  self.bSpotLightFinished = true
  if not bSuccess then
    _SP.Logger.LogWarn("[StoryMindPalace] s_S_MPG_MindPalaceGameplaySystem:OnSpotLightFinish, create failed, Key=%s", tostring(Key))
  end
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_S_MPG_MindPalaceGameplaySystem:OnUnInitialize()
  self.bUninitialized = true
  local SpotLightModule = self.ParentSubModule.MainModule:GetSubModule("SpotLight")
  if nil ~= SpotLightModule then
    SpotLightModule:RemoveSpotLight(SpotLightModule.SubModuleConfig.SpotLightKey.StoryMindPalace)
  end
  if nil ~= self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.bSpotLightRequestIssued = false
  self.bSpotLightFinished = false
end

return s_S_MPG_MindPalaceGameplaySystem
