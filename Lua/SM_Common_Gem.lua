local SM_Common_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Gem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Gem/SMC_Common_Gem"):New()
SM_Common_Gem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Gem/SL_Common_Gem"):New()

function SM_Common_Gem:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GemUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "GemModule")
end

function SM_Common_Gem:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_Gem:OnSubModuleActive(WaitingList)
end

function SM_Common_Gem:OnSubModuleClear(WaitingList)
end

function SM_Common_Gem:OnSystemFunctionActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  local SwitchParamTable = Params.ActiveParams.TmpTeamShow
  local enterOrginal
  if _SP.SPUtil.CountTableNum(SwitchParamTable) > 0 then
    self.SubSystems.GemUISystem.TmpTeamType = SwitchParamTable.TmpTeamType
    self.SubSystems.GemUISystem.TmpTeamID = SwitchParamTable.TmpTeamID
    self.SubSystems.GemUISystem.PreviewTeamID = SwitchParamTable.PreviewTeamID
    enterOrginal = SwitchParamTable.TmpTeamType
  else
    self.SubSystems.GemUISystem.TmpTeamType = 0
    self.SubSystems.GemUISystem.TmpTeamID = {}
    self.SubSystems.GemUISystem.PreviewTeamID = 1
    enterOrginal = 0
  end
  self.SubSystems.GemUISystem:RefreshGemUISystemInfo()
  self:OpenWidget("UMG_Gem_Equip")
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  local MaxGemCostRedDotId = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Max_Gem_Cost
  if RedDotUIModule and MaxGemCostRedDotId then
    RedDotUIModule:MarkStaticRedDotRead(MaxGemCostRedDotId)
  end
  if enterOrginal then
    self.SubSystems.GemUISystem:SetEnterOrginal(enterOrginal)
  end
end

function SM_Common_Gem:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_Gem:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_Gem_Equip")
end

function SM_Common_Gem:TryExitSystem()
  if self.SwitcherHandle then
    if 0 == self.SubSystems.GemUISystem.TmpTeamType then
      self:SetTeamUISystemFunctionObserverParams()
    end
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_Gem:SetTeamUISystemFunctionObserverParams()
  local TeamUISystemObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow)
  if TeamUISystemObserverHandle then
    TeamUISystemObserverHandle:SetObserverParams("PreTeamCache", {
      PreviewTeamID = self.SubSystems.GemUISystem.PreviewTeamID
    })
  end
end

return SM_Common_Gem
