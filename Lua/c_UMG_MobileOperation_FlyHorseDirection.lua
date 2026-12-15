local c_UMG_MobileOperation_FlyHorseDirection = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")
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

function c_UMG_MobileOperation_FlyHorseDirection:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.SimulateLogicKey_Top = UE.ELogicKey.LK_Key_Space
  self.SimulateLogicKey_Bottom = UE.ELogicKey.LK_Key_LeftCtrl
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.MobileOperationSystem = self:GetSubModuleSystem("MobileOperation")
  self.bPressTop = false
  self.bPressBottom = false
  self.bSilverHorseTouchMoved = false
  self.SilverHorseMoveStartTime = 0
  self.TimeOfCanTrackReport = 0.5
  self.Timer_CanTrackReport = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CanTrackReport:Bind(self, self.OnCanTrackReport)
  self.bCanTrackReport = true
  self.HandleList = {}
  if self.WidgetBP.OnAreaEnter then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnAreaEnter, self, self.OnAreaEnter)
  end
  if self.WidgetBP.OnAreaLeave then
    self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnAreaLeave, self, self.OnAreaLeave)
  end
  if self.WidgetBP.OnTouchStart and self.WidgetBP.OnTouchMove and self.WidgetBP.OnTouchEnd then
    self.OnTouchedStartHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchStart, self, self.OnTouchedStart)
    self.OnTouchedMoveHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchMove, self, self.OnTouchedMove)
    self.OnTouchedEndHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnTouchEnd, self, self.OnTouchedEnd)
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:OnUnInitialize()
  self:StopSimulateInput()
  if self.OnTouchedEndHandle and self.OnTouchedMoveHandle and self.OnTouchedEndHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedStartHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedMoveHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnTouchedEndHandle)
    self.OnTouchedStartHandle = nil
    self.OnTouchedMoveHandle = nil
    self.OnTouchedEndHandle = nil
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:OnShow()
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_MobileOperation_FlyHorseDirection:OnHidden()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  self:StopSimulateInput()
end

function c_UMG_MobileOperation_FlyHorseDirection:OnFastCoreTick(DeltaTime)
  if self.bPressTop then
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Top, true)
  end
  if self.bPressBottom then
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Bottom, true)
  end
  self.Timer_CanTrackReport:TickEvent(DeltaTime)
end

function c_UMG_MobileOperation_FlyHorseDirection:NotifyParentShownChanged(bIsShow)
  if not bIsShow then
    self:StopSimulateInput()
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:OnAreaEnter()
  local AreaName = self.WidgetBP.AreaName
  if not AreaName then
    return
  end
  if "Top" == AreaName then
    self:SimulatePressTop(true)
    self:TrackDataReport_SilverHorse_Trigger(AreaName, "1")
  elseif "Bottom" == AreaName then
    self:SimulatePressBottom(true)
    self:TrackDataReport_SilverHorse_Trigger(AreaName, "2")
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:OnAreaLeave()
  local AreaName = self.WidgetBP.AreaName
  if not AreaName then
    return
  end
  if "Top" == AreaName then
    self:SimulatePressTop(false)
  elseif "Bottom" == AreaName then
    self:SimulatePressBottom(false)
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:StopSimulateInput()
  if self.bPressTop then
    self.bPressTop = false
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Top, false)
  end
  if self.bPressBottom then
    self.bPressBottom = false
    self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Bottom, false)
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:NotifyParentShownChanged(bIsShow)
  if not bIsShow then
    self:StopSimulateInput()
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:SimulatePressTop(bIsPress)
  self.bPressTop = bIsPress
  self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Top, bIsPress)
end

function c_UMG_MobileOperation_FlyHorseDirection:SimulatePressBottom(bIsPress)
  self.bPressBottom = bIsPress
  self:SimpleSimulateLogicKeyInput(self.SimulateLogicKey_Bottom, bIsPress)
end

function c_UMG_MobileOperation_FlyHorseDirection:SimpleSimulateLogicKeyInput(ELogicKey, bIsPress)
  if self.InputSystemModule then
    if not bIsPress then
      self.InputSystemModule:SimulateLogicKeyInput(ELogicKey, 0, 0, true, UE.ESPInputTriggerType.Released)
    else
      self.InputSystemModule:SimulateLogicKeyInput(ELogicKey, 1, 1, true, UE.ESPInputTriggerType.Pressed)
    end
  end
end

function c_UMG_MobileOperation_FlyHorseDirection:OnTouchedStart()
  self.bSilverHorseTouchMoved = false
  self.bCanTrackReport = true
  self.Timer_CanTrackReport:Reset()
  self.SilverHorseMoveStartTime = _SP.socket.gettime()
  CaptureCurTouchPos(self, TrackBeginPos)
end

function c_UMG_MobileOperation_FlyHorseDirection:OnTouchedMove()
  self.bSilverHorseTouchMoved = true
end

function c_UMG_MobileOperation_FlyHorseDirection:TrackDataReport_SilverHorse_Trigger(AreaName, ButtonName)
  if not self.bCanTrackReport then
    self.SilverHorseMoveStartTime = _SP.socket.gettime()
    CaptureCurTouchPos(self, TrackBeginPos)
    return
  end
  if not self.MobileOperationSystem then
    return
  end
  local duration = _SP.socket.gettime() - self.SilverHorseMoveStartTime
  self.SilverHorseMoveStartTime = _SP.socket.gettime()
  if self.bSilverHorseTouchMoved and duration >= 0.3 then
    CaptureCurTouchPos(self, TrackEndPos)
    self.MobileOperationSystem:TrackDataReport_MobileControl_SilverHorse({
      click_type = 1,
      button_name = ButtonName,
      duration = math.floor(duration * 1000),
      begin_pos = TrackBeginPos,
      end_pos = TrackEndPos
    })
    TrackBeginPos.X = TrackEndPos.X
    TrackBeginPos.Y = TrackEndPos.Y
  else
    self.MobileOperationSystem:TrackDataReport_MobileControl_SilverHorse({click_type = 2, button_name = ButtonName})
  end
  self.bCanTrackReport = false
  self.Timer_CanTrackReport:Start(false, self.TimeOfCanTrackReport)
end

function c_UMG_MobileOperation_FlyHorseDirection:OnTouchedEnd()
  self.bSilverHorseTouchMoved = false
  self.SilverHorseMoveStartTime = 0
  self.Timer_CanTrackReport:Reset()
end

function c_UMG_MobileOperation_FlyHorseDirection:OnCanTrackReport()
  self.bCanTrackReport = true
end

return c_UMG_MobileOperation_FlyHorseDirection
