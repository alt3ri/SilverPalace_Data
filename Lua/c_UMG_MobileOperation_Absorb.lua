local c_UMG_MobileOperation_Absorb = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")
local TrackBeginPos = UE.FVector2D(0, 0)
local TrackEndPos = UE.FVector2D(0, 0)

local function CaptureCurTouchPos(Controller, InCache)
  local CurTouchPos = Controller.WidgetBP.CurTouchPos
  if not CurTouchPos then
    return
  end
  InCache.X = CurTouchPos.X
  InCache.Y = CurTouchPos.Y
end

function c_UMG_MobileOperation_Absorb:OnInitialize()
  self:OnInitialize_Base()
  self.MobileOperationSystem = self:GetSubModuleSystem("MobileOperation")
  self.SilverHandMoveStartTime = 0
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.FocusModule = self:GetOtherSubModule("FocusSubModule")
  if self.FocusModule then
    self.OnAbsorbStateChangeHandle = self.FocusModule:RegisterOnAbsorbStateChanged(self, self.OnAbsorbStateChange)
    self.OnCaptureStateChangeHandle = self.FocusModule:RegisterOnCaptureStateChanged(self, self.OnCaptureStateChange)
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_MobileOperation_Absorb:OnUnInitialize()
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.OnAbsorbStateChangeHandle then
    self.FocusModule:UnRegisterOnAbsorbStateChanged(self.OnAbsorbStateChangeHandle)
    self.OnAbsorbStateChangeHandle = nil
  end
  if self.OnCaptureStateChangeHandle then
    self.FocusModule:UnRegisterOnCaptureStateChanged(self.OnCaptureStateChangeHandle)
    self.OnCaptureStateChangeHandle = nil
  end
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_Absorb:OnTouchedStart()
  self.SilverHandMoveStartTime = _SP.socket.gettime()
  CaptureCurTouchPos(self, TrackBeginPos)
  if not self.InputSystemModule then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0)
  end
end

function c_UMG_MobileOperation_Absorb:OnTouchedMove()
end

function c_UMG_MobileOperation_Absorb:OnHidden()
  if self.FocusModule and (self.FocusModule:IsAbsorbing() or self.FocusModule:IsCaptureHolding()) then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
  self:OnHidden_Base()
end

function c_UMG_MobileOperation_Absorb:OnTouchedEnd()
  local duration = _SP.socket.gettime() - self.SilverHandMoveStartTime
  if duration >= 0.5 then
    if self.MobileOperationSystem then
      CaptureCurTouchPos(self, TrackEndPos)
      self.MobileOperationSystem:TrackDataReport_MobileControl_SilverHand({
        click_type = 1,
        duration = math.floor(duration * 1000),
        begin_pos = TrackBeginPos,
        end_pos = TrackEndPos
      })
    end
  elseif self.MobileOperationSystem then
    CaptureCurTouchPos(self, TrackEndPos)
    self.MobileOperationSystem:TrackDataReport_MobileControl_SilverHand({click_type = 2})
  end
  self.SilverHandMoveStartTime = 0
  if not self.InputSystemModule or not self.FocusModule then
    return
  end
  if self.FocusModule:IsAbsorbing() then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
end

function c_UMG_MobileOperation_Absorb:OnAbsorbStateChange(Absorbing)
  if Absorbing then
    self:SetShowSkillsButton(true)
  end
end

function c_UMG_MobileOperation_Absorb:OnCaptureStateChange(bIsCapture)
  if bIsCapture then
    if self.WidgetBP.Skills_Loop then
      self.WidgetBP.Skills_Loop:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Skills_Loop:PlayAnimation(self.WidgetBP.Skills_Loop.Common_In)
    end
  elseif self.WidgetBP.Skills_Loop then
    self.WidgetBP.Skills_Loop:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_MobileOperation_Absorb:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj.EWS
  if FromWorldState == UE.EWorldState.EWS_Focus then
    self:SetShowSkillsButton(false)
  end
end

return c_UMG_MobileOperation_Absorb
