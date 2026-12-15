local SM_Common_Roulette = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Roulette.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Roulette/SMC_Common_Roulette"):New()
SM_Common_Roulette.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Roulette/SL_Common_Roulette"):New()

function SM_Common_Roulette:OnInitialize(MainModuleConfig)
  self.ModuleSystem = self:GetSubModuleSystem("RouletteUISystem")
  local Controller = self:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SystemFunctionControllerHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RouletteUI)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionSwitchStart(self, self.OnSystemFunctionSwitchStart)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "RouletteUI")
end

function SM_Common_Roulette:OnUnInitialize()
  if self.SystemFunctionControllerHandle then
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionSwitchStart()
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionDeActive()
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_Roulette:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  self.SwitcherHandle = SwitcherHandle
end

function SM_Common_Roulette:OnSystemFunctionActive(Params)
  self.ModuleSystem:OpenWidget()
end

function SM_Common_Roulette:OnSystemFunctionDeActive(Params)
  self.ModuleSystem:CloseWidget()
end

function SM_Common_Roulette:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_Roulette:OpenRoulette()
  _SP.SystemFunctionController:SwitchDependentGroup("RouletteUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RouletteUI", {}, false)
end

return SM_Common_Roulette
