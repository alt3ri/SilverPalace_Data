local SM_Common_AbyssTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AbyssTeam.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AbyssTeam/SMC_Common_AbyssTeam"):New()
SM_Common_AbyssTeam.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AbyssTeam/SL_Common_AbyssTeam"):New()

function SM_Common_AbyssTeam:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.AbyssFormation)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_Common_AbyssTeam:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_Common_AbyssTeam:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local UISystem = self:GetSubModuleSystem("AbyssTeamUISystem")
  if Params.ActiveParams.Normal and _SP.SPUtil.CountTableNum(Params.ActiveParams.Normal) > 0 then
    local ParamTable = Params.ActiveParams.Normal
    UISystem.AbyssID = ParamTable.AbyssID
    UISystem.LayerIndex = ParamTable.LayerIndex
  else
    UISystem.AbyssID = 1000
    UISystem.LayerIndex = 3
    _SP.Logger.LogError("SM_Common_AbyssTeam: OnSystemFunctionActive, Not Init AbyssID and LayerIndex")
  end
  UISystem:InitAbyssInfo()
  self:OpenWidget("UMG_AbyssTeam")
end

function SM_Common_AbyssTeam:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_AbyssTeam")
  self.SubSystems.AbyssTeamUISystem:ResetCharacterFilterAndSort()
end

function SM_Common_AbyssTeam:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_AbyssTeam
