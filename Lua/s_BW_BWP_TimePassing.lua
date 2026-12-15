local s_BW_BWP_TimePassing = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_BWP_TimePassing:OnConstruct()
end

function s_BW_BWP_TimePassing:OnInitialize()
end

function s_BW_BWP_TimePassing:OnUnInitialize()
  self.TimePassTimer = nil
  self.StartSetTODTimer = nil
  self.FadeOutTimer = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_BW_BWP_TimePassing:TryExitSystem()
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:TryExit()
  end
end

function s_BW_BWP_TimePassing:TickTimePass(deltaTime)
  if self.TimePassTimer then
    self.TimePassTimer:TickEvent(deltaTime)
  end
  if self.StartSetTODTimer then
    self.StartSetTODTimer:TickEvent(deltaTime)
  end
  if self.FadeOutTimer then
    self.FadeOutTimer:TickEvent(deltaTime)
  end
end

function s_BW_BWP_TimePassing:StartTimePass(GameplaySystemHandle, Params)
  self.GameplaySystemHandle = GameplaySystemHandle
  self.NewTime = Params.NewTime or 0
  self.PassTime = Params.PassTime or 0
  _SP.Logger.LogFormat("s_BW_BWP_TimePassing:StartTimePass")
  local TimePassController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BigWorld_TimePass")
  TimePassController:SetGameTime(self.NewTime, self.PassTime)
  self.StartSetTODTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.StartSetTODTimer:Bind(self, self.OnStartSetTODTimerEnd)
  self.StartSetTODTimer:Start(false, 1)
  self.TimePassTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimePassTimer:Bind(self, self.OnBeginFadeOut)
  self.TimePassTimer:Start(false, 2.5)
  self.FadeOutTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.FadeOutTimer:Bind(self, self.TryExitSystem)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.TickTimePass)
  self.ParentSubModule:OpenWidget("UMG_BigWorld_TimePass")
end

function s_BW_BWP_TimePassing:StopTimePass()
  self.GameplaySystemHandle = nil
  self.StartSetTODTimer = nil
  self.TimePassTimer = nil
  self.FadeOutTimer = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_BW_BWP_TimePassing:OnStartSetTODTimerEnd()
  local GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if nil ~= GameBigWorldTimeModule then
    GameBigWorldTimeModule:UpdateTOD()
  end
end

function s_BW_BWP_TimePassing:OnBeginFadeOut()
  self.ParentSubModule:CloseWidget("UMG_BigWorld_TimePass")
  local GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil ~= GameplaySystemDispatcher and not GameplaySystemDispatcher:IsWaitingQueueEmpty() then
    self:TryExitSystem()
    return
  end
  if nil ~= self.FadeOutTimer then
    self.FadeOutTimer:Start(false, 0.4)
  else
    self:TryExitSystem()
  end
end

return s_BW_BWP_TimePassing
