local lt_ListAnimationIn = {}

function lt_ListAnimationIn:OnConstruct(ParentController, Callback, AnimDelay)
  self.ParentController = ParentController
  self.Callback = Callback
  self.AnimDelay = AnimDelay or 0.01
  self.bInTick = false
  self.curIndex = 0
  self.FrameDelay = 0
  self.AnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimTimer:Bind(self, self.AnimPlay)
end

function lt_ListAnimationIn:OnDestruct()
end

function lt_ListAnimationIn:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function lt_ListAnimationIn:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function lt_ListAnimationIn:Reset()
  self.AnimTimer:Reset()
  self.bInTick = false
  self.beforeStartTick = false
  self.curIndex = 0
  self.FrameDelay = 0
end

function lt_ListAnimationIn:BeginTick(ListNum)
  self:Reset()
  self.ListNum = ListNum or 0
  self.bInTick = true
  self.beforeStartTick = true
end

function lt_ListAnimationIn:OnCoreTick(DeltaTime)
  if self.bInTick then
    self.FrameDelay = self.FrameDelay + 1
    if 5 == self.FrameDelay then
      self.FrameDelay = 0
      self.beforeStartTick = false
      self:BeginPlayAnim()
    end
    self.AnimTimer:TickEvent(DeltaTime)
  end
end

function lt_ListAnimationIn:BeginPlayAnim()
  self.AnimTimer:Start(true, self.AnimDelay)
end

function lt_ListAnimationIn:AnimPlay()
  if not self.ParentController or self.ListNum <= 0 then
    _SP.Logger.LogFormat("lt_ListAnimationIn: AnimPlay(): ParentController or List is nil")
  end
  self.curIndex = self.curIndex + 1
  if self.curIndex <= 0 then
    return
  elseif self.curIndex > 0 and self.curIndex <= self.ListNum then
    self.Callback(self.ParentController, self.curIndex)
  else
    self:FinishTick()
  end
end

function lt_ListAnimationIn:FinishTick()
  self:Reset()
end

function lt_ListAnimationIn:CheckIsFirstIn(nowIndex)
  return self.bInTick and nowIndex > self.curIndex
end

return lt_ListAnimationIn
