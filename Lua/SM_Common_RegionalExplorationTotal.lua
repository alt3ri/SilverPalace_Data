local SM_Common_RegionalExplorationTotal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_RegionalExplorationTotal.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/SMC_Common_RegionalExplorationTotal"):New()
SM_Common_RegionalExplorationTotal.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/SL_Common_RegionalExplorationTotal"):New()

function SM_Common_RegionalExplorationTotal:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationTotal)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "RegionalExplorationTotal")
end

function SM_Common_RegionalExplorationTotal:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_RegionalExplorationTotal:OnSubModuleActive(WaitingList)
end

function SM_Common_RegionalExplorationTotal:OnSubModuleClear(WaitingList)
end

function SM_Common_RegionalExplorationTotal:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local UISystem = self.SubSystems.RegionalExplorationTotalUISystem
  if Params.SwitcherParams then
    UISystem.curAreaID = Params.SwitcherParams.AreaID
    UISystem.curRegionID = Params.SwitcherParams.RegionID
  elseif Params.ActiveParams.Normal and _SP.SPUtil.CountTableNum(Params.ActiveParams.Normal) > 0 then
    local ParamTable = Params.ActiveParams.Normal
    UISystem.curAreaID = ParamTable.AreaID
    UISystem.curRegionID = ParamTable.RegionID
  end
  self:OpenWidget("UMG_RegionalExplorationTotal_Main")
end

function SM_Common_RegionalExplorationTotal:OnSystemFunctionDeActive(Params)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationTotal, {
      AreaID = self.SubSystems.RegionalExplorationTotalUISystem.curAreaID,
      RegionID = self.SubSystems.RegionalExplorationTotalUISystem.curRegionID
    })
  end
  self:CloseWidget("UMG_RegionalExplorationTotal_Main")
end

function SM_Common_RegionalExplorationTotal:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_RegionalExplorationTotal
