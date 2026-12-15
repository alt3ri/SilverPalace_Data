local SM_Common_Sneak = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Sneak.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Sneak/SMC_Common_Sneak"):New()

function SM_Common_Sneak:OnInitialize(MainModuleConfig)
  self.StoryModule = self:GetOtherSubModule("Story")
  if not self.StoryModule then
    _SP.Logger.LogWarn("SM_Common_Sneak: OnInitialize StoryModule is nil")
    return
  end
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SneakFail)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_Common_Sneak:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_Common_Sneak:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.Normal and _SP.SPUtil.CountTableNum(Params.ActiveParams.Normal) > 0 then
    local ParamTable = Params.ActiveParams.Normal
    self.BattleFailedTitleID = ParamTable.BattleFailedTitleID
    self.BattleFailedTipsID = ParamTable.BattleFailedTipsID
  end
  self:OpenWidget("UMG_Sneak_Fail")
end

function SM_Common_Sneak:OnSystemFunctionDeActive(Params)
end

function SM_Common_Sneak:TryExitSystem(DeActiveFuncType)
  if 1 == DeActiveFuncType then
    self.StoryModule:QuitGameplay()
  elseif 2 == DeActiveFuncType then
    self.StoryModule:Rechallenge()
  end
end

return SM_Common_Sneak
