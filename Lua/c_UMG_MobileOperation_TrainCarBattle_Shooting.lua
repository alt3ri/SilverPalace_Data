local c_UMG_MobileOperation_TrainCarBattle_Shooting = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_TrainCarBattle_Shooting:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Button_HeadItem then
    _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Shooting:OnInitialize bind Click")
    self.OnPressedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Skills_Button.Button_HeadItem.OnPressed, self, self.BindEvent_BtnClickArea_OnPressed)
    self.OnReleasedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Skills_Button.Button_HeadItem.OnReleased, self, self.BindEvent_BtnClickArea_OnReleased)
  end
  if self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_MobileOperation_TrainCarBattle_Shooting:OnUnInitialize()
  if self.OnPressedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnPressedBindID)
    self.OnPressedBindID = nil
  end
  if self.OnReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnReleasedBindID)
    self.OnReleasedBindID = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  self.SendLogicKey = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Shooting:OnFastCoreTick(DeltaTime)
  if self.SendLogicKey and self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Pressed)
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Shooting:BindEvent_BtnClickArea_OnPressed()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Shooting:BindEvent_BtnClickArea_OnPressed")
  if not self.InputSystemModule then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Pressed)
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
    end
    self.SendLogicKey = true
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Shooting:BindEvent_BtnClickArea_OnReleased()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Shooting:BindEvent_BtnClickArea_OnReleased")
  self.SendLogicKey = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Shooting:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj and FromStateObj.EWS
  if FromWorldState ~= UE.EWorldState.EWS_Fight then
    self.SendLogicKey = false
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  end
end

return c_UMG_MobileOperation_TrainCarBattle_Shooting
