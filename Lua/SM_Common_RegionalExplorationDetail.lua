local SM_Common_RegionalExplorationDetail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_RegionalExplorationDetail.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationDetail/SMC_Common_RegionalExplorationDetail"):New()
SM_Common_RegionalExplorationDetail.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationDetail/SL_Common_RegionalExplorationDetail"):New()

function SM_Common_RegionalExplorationDetail:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "RegionalExplorationDetail")
end

function SM_Common_RegionalExplorationDetail:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_RegionalExplorationDetail:OnSubModuleActive(WaitingList)
end

function SM_Common_RegionalExplorationDetail:OnSubModuleClear(WaitingList)
end

function SM_Common_RegionalExplorationDetail:NeedAutoTickSystem()
  return true
end

function SM_Common_RegionalExplorationDetail:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local UISystem = self:GetSubModuleSystem("RegionalExplorationDetailUISystem")
  if Params.SwitcherParams then
    UISystem.RegionID = Params.SwitcherParams.RegionID
    UISystem.SubRegionID = Params.SwitcherParams.SubRegionID
    UISystem.SubRegionIndex = Params.SwitcherParams.SubRegionIndex or UISystem:GetIndexBySubRegionID(Params.SwitcherParams.SubRegionID)
  elseif Params.ActiveParams.Normal and _SP.SPUtil.CountTableNum(Params.ActiveParams.Normal) > 0 then
    local ParamTable = Params.ActiveParams.Normal
    UISystem.RegionID = ParamTable.RegionID
    UISystem.SubRegionID = ParamTable.SubRegionID
    UISystem.SubRegionIndex = ParamTable.SubRegionIndex or UISystem:GetIndexBySubRegionID(ParamTable.SubRegionID)
  else
    UISystem.RegionID = 100001001
    UISystem.SubRegionID = 100001001001
    UISystem.SubRegionIndex = 1
  end
  self:OpenWidget("UMG_RegionalExplorationDetail")
end

function SM_Common_RegionalExplorationDetail:OnSystemFunctionDeActive(Params)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail, {
      RegionID = self.SubSystems.RegionalExplorationDetailUISystem.RegionID,
      SubRegionID = self.SubSystems.RegionalExplorationDetailUISystem.SubRegionID,
      SubRegionIndex = self.SubSystems.RegionalExplorationDetailUISystem.SubRegionIndex
    })
  end
  self:CloseWidget("UMG_RegionalExplorationDetail")
end

function SM_Common_RegionalExplorationDetail:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_RegionalExplorationDetail
