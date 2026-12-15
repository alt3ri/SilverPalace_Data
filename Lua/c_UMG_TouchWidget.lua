local c_UMG_TouchWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DEFAULT_QUICK_TOUCH_MAX_DURATION = 0.2

function c_UMG_TouchWidget:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ReactorTipsRender = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bInPinchState = false
  self.CurPinchValue = 0
  self.ActivePinchFrameCount = 0
  self.PinchToZoomRate = self.WidgetBP.PinchToZoomRate or 10
  self.QuickTouchMaxDuration = self.WidgetBP.QuickTouchMaxDuration
  if type(self.QuickTouchMaxDuration) ~= "number" or self.QuickTouchMaxDuration <= 0 then
    self.QuickTouchMaxDuration = DEFAULT_QUICK_TOUCH_MAX_DURATION
  end
  self:ResetQuickTouchState()
end

function c_UMG_TouchWidget:OnUnInitialize()
  self:StopPinch()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  if self.OnRecognizePinchHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnRecognizePinchHandle)
    self.OnRecognizePinchHandle = nil
  end
  if self.OnTouchedStartHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle)
    self.OnTouchedStartHandle = nil
  end
  if self.OnTouchedMoveHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedMoveHandle)
    self.OnTouchedMoveHandle = nil
  end
  if self.OnTouchedEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedEndHandle)
    self.OnTouchedEndHandle = nil
  end
  self:ResetQuickTouchState()
end

function c_UMG_TouchWidget:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function c_UMG_TouchWidget:ShowByWorldState(WorldState)
  local showtbl = {
    [UE.EWorldState.EWS_Min] = 0,
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Focus] = 1,
    [UE.EWorldState.EWS_Interrogate] = 0,
    [UE.EWorldState.EWS_PreFight] = 1,
    [UE.EWorldState.EWS_Fight] = 1,
    [UE.EWorldState.EWS_PostFight] = 1,
    [UE.EWorldState.EWS_Dialogue] = 0,
    [UE.EWorldState.EWS_Die] = 1,
    [UE.EWorldState.EWS_Max] = 0
  }
  if 1 == showtbl[WorldState] then
    self.ParentSubModule:OpenWidget(self.WidgetName)
  else
    self.ParentSubModule:CloseWidget(self.WidgetName)
  end
end

function c_UMG_TouchWidget:OnShow()
end

function c_UMG_TouchWidget:OnHidden()
  self:StopPinch()
  self:ResetQuickTouchState()
end

function c_UMG_TouchWidget:OnCoreTick(DeltaTime)
  if self.ActivePinchFrameCount <= 0 then
    self:StopPinch()
  else
    self.ActivePinchFrameCount = self.ActivePinchFrameCount - 1
  end
end

function c_UMG_TouchWidget:OnRecognizePinch()
  local PinchValue = self.WidgetBP.PinchValue
  if not PinchValue then
    return
  end
  self.ActivePinchFrameCount = 2
  if not self.bInPinchState then
    self:StartPinch(PinchValue)
  elseif not self:NearlyEqual(PinchValue, self.CurPinchValue) then
    local Diff = PinchValue - self.CurPinchValue
    self.CurPinchValue = PinchValue
    self:OnPinchValueChange(Diff)
  end
end

local SMALL_NUMBER = 1.0E-4

function c_UMG_TouchWidget:NearlyEqual(A, B)
  if not A or not B then
    return false
  end
  return math.abs(A - B) <= SMALL_NUMBER
end

function c_UMG_TouchWidget:StartPinch(PinchValue)
  if self.bInPinchState then
    return
  end
  self.bInPinchState = true
  self.CurPinchValue = PinchValue
  if self.InputSystemModule then
    self.InputSystemModule:SetForbidPlayerLookInput(true)
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  _SP.Logger.Log("c_UMG_TouchWidget:StartPinch")
end

function c_UMG_TouchWidget:StopPinch()
  if not self.bInPinchState then
    return
  end
  self.bInPinchState = false
  if self.InputSystemModule then
    self.InputSystemModule:SetForbidPlayerLookInput(false)
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  _SP.Logger.Log("c_UMG_TouchWidget:StopPinch")
end

function c_UMG_TouchWidget:OnPinchValueChange(Diff)
  if not self.InputSystemModule then
    return
  end
  self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_MouseWheel, Diff * self.PinchToZoomRate, 0, true)
end

function c_UMG_TouchWidget:Debug_GetPinchToZoomRate()
  return self.PinchToZoomRate
end

function c_UMG_TouchWidget:Debug_SetPinchToZoomRate(PinchToZoomRate)
  if type(PinchToZoomRate) ~= "number" then
    return
  end
  self.PinchToZoomRate = PinchToZoomRate
end

function c_UMG_TouchWidget:ResetQuickTouchState()
  self.QuickTouchStartTime = nil
  self.bQuickTouchInvalid = false
end

function c_UMG_TouchWidget:OnTouchedStart(DelegateID, Position)
  self.QuickTouchStartTime = os.clock()
  self.bQuickTouchInvalid = false
end

function c_UMG_TouchWidget:OnTouchedMove(DelegateID, Position)
  if not self.QuickTouchStartTime then
    return
  end
  self.bQuickTouchInvalid = true
end

function c_UMG_TouchWidget:OnTouchedEnd(DelegateID, Position)
  local StartTime = self.QuickTouchStartTime
  local bInvalid = self.bQuickTouchInvalid
  self:ResetQuickTouchState()
  if not StartTime or bInvalid then
    return
  end
  if os.clock() - StartTime >= self.QuickTouchMaxDuration then
    return
  end
  if self.ParentSubModule.MultiDelegate_OnQuickTouch then
    self.ParentSubModule.MultiDelegate_OnQuickTouch:Broadcast(Position)
  end
end

return c_UMG_TouchWidget
