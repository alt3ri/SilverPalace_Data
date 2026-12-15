local lt_UIBlurController = {}

local function IsValidWidget(Widget)
  return nil ~= Widget and UE.UKismetSystemLibrary.IsValid(Widget)
end

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value > -math.huge and Value < math.huge
end

function lt_UIBlurController:OnConstruct()
  self.ShowBlurCount = 0
  self.bCurrentShowBlur = false
  self.BlurProgress = 0
  self.TargetBlurProgress = 0
  self.BlurDuration = 0
  self.BlurMaxStrength = 0
  self.FastTickHandle = nil
  self.bTravelSuppressed = false
  self.BackGroundBlur_MainWidget = nil
  self.BlurWidget = nil
  self.bDestroyed = false
end

function lt_UIBlurController:StopFastTick()
  local Handle = self.FastTickHandle
  self.FastTickHandle = nil
  if nil == Handle then
    return
  end
  local Ticker = _SP.LuaCoreTicker
  if not IsValidWidget(Ticker) or type(Ticker.UnRegisterLuaCoreTick_FastTick) ~= "function" then
    _SP.Logger.LogError("lt_UIBlurController: FastTick unregister is unavailable")
    return
  end
  Ticker:UnRegisterLuaCoreTick_FastTick(Handle)
end

function lt_UIBlurController:HideBlurImmediately()
  self:StopFastTick()
  if IsValidWidget(self.BlurWidget) then
    self.BlurWidget:SetBlurStrength(0)
    self.BlurWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BlurProgress = 0
  self.TargetBlurProgress = 0
  self.bCurrentShowBlur = false
end

function lt_UIBlurController:ResolveBlurWidget()
  local MainWidget = _SP.UIManager and _SP.UIManager:GetMainWidget()
  local BlurOwner, BlurWidget
  if IsValidWidget(MainWidget) then
    BlurOwner = MainWidget.WBP_MainUI_WidgetBlur
    if IsValidWidget(BlurOwner) then
      BlurWidget = BlurOwner.SPBackgroundBlur_MainWidget
    end
  end
  if BlurOwner ~= self.BackGroundBlur_MainWidget or BlurWidget ~= self.BlurWidget then
    self:HideBlurImmediately()
    self.BackGroundBlur_MainWidget = BlurOwner
    self.BlurWidget = BlurWidget
    self:HideBlurImmediately()
  end
  return IsValidWidget(BlurOwner) and IsValidWidget(BlurWidget)
end

function lt_UIBlurController:ReadBlurConfig()
  if not IsValidWidget(self.BackGroundBlur_MainWidget) then
    _SP.Logger.LogError("lt_UIBlurController: blur configuration Widget is invalid")
    self:HideBlurImmediately()
    return false
  end
  local Duration = self.BackGroundBlur_MainWidget.BlurTime
  local Strength = self.BackGroundBlur_MainWidget.BlurShow
  if not IsFiniteNumber(Duration) or not IsFiniteNumber(Strength) then
    _SP.Logger.LogError("lt_UIBlurController: invalid BlurTime or BlurShow")
    self:HideBlurImmediately()
    return false
  end
  self.BlurDuration = Duration
  self.BlurMaxStrength = math.min(math.max(Strength, 0), 100)
  return true
end

function lt_UIBlurController:StartFastTick()
  if self.FastTickHandle ~= nil then
    return true
  end
  local Ticker = _SP.LuaCoreTicker
  if not (not self.bDestroyed and not self.bTravelSuppressed and IsValidWidget(Ticker)) or type(Ticker.RegisterLuaCoreTick_FastTick) ~= "function" or "function" ~= type(Ticker.UnRegisterLuaCoreTick_FastTick) then
    _SP.Logger.LogError("lt_UIBlurController: FastTick is unavailable")
    self:HideBlurImmediately()
    return false
  end
  local Handle = Ticker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
  if nil == Handle then
    _SP.Logger.LogError("lt_UIBlurController: failed to register FastTick")
    self:HideBlurImmediately()
    return false
  end
  self.FastTickHandle = Handle
  return true
end

function lt_UIBlurController:FinishFadeIn()
  if not IsValidWidget(self.BlurWidget) then
    _SP.Logger.LogError("lt_UIBlurController: FinishFadeIn has no valid blur Widget")
    self:HideBlurImmediately()
    return
  end
  if not (not self.bDestroyed and not self.bTravelSuppressed and 1 == self.TargetBlurProgress and IsFiniteNumber(self.ShowBlurCount)) or self.ShowBlurCount <= 0 or not IsFiniteNumber(self.BlurMaxStrength) then
    self:HideBlurImmediately()
    return
  end
  self.BlurProgress = 1
  self.TargetBlurProgress = 1
  self.BlurWidget:RefreshBlurRenderingWithStrength(self.BlurMaxStrength)
  self.bCurrentShowBlur = true
  self:StopFastTick()
end

function lt_UIBlurController:BeginTransition(TargetProgress)
  if not (IsFiniteNumber(self.BlurDuration) and IsFiniteNumber(self.BlurMaxStrength) and IsFiniteNumber(self.ShowBlurCount) and not (self.ShowBlurCount < 0) and IsFiniteNumber(self.BlurProgress)) or self.BlurProgress < 0 or self.BlurProgress > 1 or 0 ~= TargetProgress and 1 ~= TargetProgress then
    _SP.Logger.LogError("lt_UIBlurController: invalid blur transition endpoint or configuration")
    self:HideBlurImmediately()
    return
  end
  if self.bDestroyed or self.bTravelSuppressed or 1 == TargetProgress and self.ShowBlurCount <= 0 then
    self:HideBlurImmediately()
    return
  end
  self.TargetBlurProgress = TargetProgress
  self.bCurrentShowBlur = 1 == TargetProgress
  if self.BlurDuration <= 0 or self.BlurMaxStrength <= 0 or self.BlurProgress == TargetProgress then
    if 0 == TargetProgress then
      self:HideBlurImmediately()
    else
      self:FinishFadeIn()
    end
    return
  end
  self:StartFastTick()
end

function lt_UIBlurController:OnFastTick(DeltaTime)
  if self.bDestroyed or self.FastTickHandle == nil then
    return
  end
  if self.bTravelSuppressed then
    self:HideBlurImmediately()
    return
  end
  if not IsValidWidget(self.BackGroundBlur_MainWidget) or not IsValidWidget(self.BlurWidget) then
    _SP.Logger.LogError("lt_UIBlurController: blur Widget became invalid during transition")
    self:HideBlurImmediately()
    return
  end
  if not (IsFiniteNumber(self.BlurDuration) and not (self.BlurDuration <= 0) and IsFiniteNumber(self.BlurProgress) and not (self.BlurProgress < 0) and not (self.BlurProgress > 1) and (0 == self.TargetBlurProgress or 1 == self.TargetBlurProgress) and IsFiniteNumber(self.BlurMaxStrength) and IsFiniteNumber(self.ShowBlurCount)) or self.ShowBlurCount < 0 then
    _SP.Logger.LogError("lt_UIBlurController: invalid active blur transition state")
    self:HideBlurImmediately()
    return
  end
  if not IsFiniteNumber(DeltaTime) then
    _SP.Logger.LogError("lt_UIBlurController: invalid FastTick DeltaTime")
    self:HideBlurImmediately()
    return
  end
  if DeltaTime <= 0 then
    return
  end
  if 1 == self.TargetBlurProgress and self.ShowBlurCount <= 0 then
    self:HideBlurImmediately()
    return
  end
  local PreviousProgress = self.BlurProgress
  local Step = DeltaTime / self.BlurDuration
  if 1 == self.TargetBlurProgress then
    self.BlurProgress = math.min(self.BlurProgress + Step, 1)
    if 1 == self.BlurProgress then
      self:FinishFadeIn()
      return
    end
  else
    self.BlurProgress = math.max(self.BlurProgress - Step, 0)
    if 0 == self.BlurProgress then
      self:HideBlurImmediately()
      return
    end
  end
  if self.BlurProgress == PreviousProgress then
    _SP.Logger.LogError("lt_UIBlurController: positive FastTick delta cannot advance blur progress")
    self:HideBlurImmediately()
    return
  end
  self.BlurWidget:RefreshBlurRenderingWithStrength(self.BlurProgress * self.BlurMaxStrength)
end

function lt_UIBlurController:StartBlur(Tag)
  if self.bDestroyed then
    return
  end
  self.ShowBlurCount = self.ShowBlurCount + 1
  _SP.Logger.LogWithGFrameNumber("lt_UIBlurController:StartBlur Tag : %s ShowBlurCount : %s", tostring(Tag), tostring(self.ShowBlurCount))
  if not self:ResolveBlurWidget() then
    _SP.Logger.LogError("lt_UIBlurController: StartBlur has no valid main blur Widget")
    self:HideBlurImmediately()
    return
  end
  if self.bTravelSuppressed then
    self:HideBlurImmediately()
    return
  end
  if self.bCurrentShowBlur then
    if self.BlurProgress < 1 then
      self:StartFastTick()
    end
    return
  end
  if not self:ReadBlurConfig() then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_UIBlurController:DoStartBlur")
  self.BlurWidget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  if 0 == self.BlurProgress then
    self.BlurWidget:SetBlurStrength(0)
    self.BlurWidget:RefreshBlurRendering()
  end
  self:BeginTransition(1)
end

function lt_UIBlurController:EndBlur(Tag)
  if self.bDestroyed then
    return
  end
  self.ShowBlurCount = math.max(self.ShowBlurCount - 1, 0)
  _SP.Logger.LogWithGFrameNumber("lt_UIBlurController:EndBlur Tag : %s ShowBlurCount : %s", tostring(Tag), tostring(self.ShowBlurCount))
  if not self:ResolveBlurWidget() then
    _SP.Logger.LogError("lt_UIBlurController: EndBlur has no valid main blur Widget")
    self:HideBlurImmediately()
    return
  end
  if self.ShowBlurCount > 0 then
    if self.bTravelSuppressed then
      self:HideBlurImmediately()
      return
    end
    if not self.bCurrentShowBlur and self:ReadBlurConfig() then
      self.BlurWidget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
      self.BlurWidget:RefreshBlurRendering()
      self:BeginTransition(1)
    elseif self.bCurrentShowBlur and self.BlurProgress < 1 then
      self:StartFastTick()
    end
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_UIBlurController:DoEndBlur")
  if self:ReadBlurConfig() then
    self:BeginTransition(0)
  end
end

function lt_UIBlurController:OnBeforeLevelTravel()
  if self.bDestroyed then
    return
  end
  self.bTravelSuppressed = true
  self:ResolveBlurWidget()
  self:HideBlurImmediately()
end

function lt_UIBlurController:OnAfterLevelTravel()
  if self.bDestroyed then
    return
  end
  self.bTravelSuppressed = false
  self:ResetBlur()
end

function lt_UIBlurController:ResetBlur()
  if self.bDestroyed then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_UIBlurController:ResetBlur")
  self:ResolveBlurWidget()
  self:HideBlurImmediately()
  self.ShowBlurCount = 0
end

function lt_UIBlurController:OnDestroy()
  self.bDestroyed = true
  self:HideBlurImmediately()
  self.ShowBlurCount = 0
  self.BackGroundBlur_MainWidget = nil
  self.BlurWidget = nil
end

return lt_UIBlurController
