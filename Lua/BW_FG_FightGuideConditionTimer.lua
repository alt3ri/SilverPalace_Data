local BW_FG_FightGuideConditionTimer = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionTimer:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.CountdownTimer = nil
  self.CoreTickHandle = nil
end

function BW_FG_FightGuideConditionTimer:OnCondition(Args)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local CountdownTime = tonumber(Args[1]) / 1000
  if not CountdownTime then
    _SP.Logger.LogError("BW_FG_FightGuideConditionTimer:OnCondition - CountdownTime is nil")
    self:Trigger()
    return
  end
  if CountdownTime <= 0 then
    _SP.Logger.LogError("BW_FG_FightGuideConditionTimer:OnCondition - CountdownTime is less than or equal to 0")
    self:Trigger()
    return
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionTimer:OnCondition - CountdownTime: %s", CountdownTime)
  self.CountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CountdownTimer:Bind(self, self.OnCountdownFinish)
  self.CountdownTimer:Start(false, CountdownTime)
end

function BW_FG_FightGuideConditionTimer:OnCountdownFinish()
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionTimer:OnCountdownFinish - %s", self.GuideID)
  self:Trigger()
end

function BW_FG_FightGuideConditionTimer:Pause()
  if self.CountdownTimer then
    self.CountdownTimer:Pause()
  end
end

function BW_FG_FightGuideConditionTimer:Resume()
  if self.CountdownTimer then
    self.CountdownTimer:Continue()
  end
end

function BW_FG_FightGuideConditionTimer:OnUnInit()
  if self.CountdownTimer then
    self.CountdownTimer:UnBind()
    self.CountdownTimer = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionTimer:OnCoreTick(DeltaTime)
  self.CountdownTimer:TickEvent(DeltaTime)
end

return _SP.LuaClass(BW_FG_FightGuideConditionTimer)
