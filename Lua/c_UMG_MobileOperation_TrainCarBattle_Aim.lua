local c_UMG_MobileOperation_TrainCarBattle_Aim = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnInitialize()
  self:OnInitialize_Base()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.IsAim = false
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnUnInitialize()
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  self.IsAim = false
  self:AimSwitch(false)
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:AimSwitch(IsAim)
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:AimSwitch IsAim:%s ", tostring(IsAim))
  self.IsAim = IsAim
  if self.IsAim then
    self.SendLogicKey = true
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, true, UE.ESPInputTriggerType.Hold)
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
    end
    if self.WidgetBP.Skills_Loop then
      self.WidgetBP.Skills_Loop:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Skills_Loop:PlayAnimation(self.WidgetBP.Skills_Loop.Common_In)
    end
  else
    self.SendLogicKey = false
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    if self.WidgetBP.Skills_Loop then
      self.WidgetBP.Skills_Loop:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnFastCoreTick(DeltaTime)
  if self.SendLogicKey and self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse1, 1, 1, true, UE.ESPInputTriggerType.Hold)
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedStart()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedStart 1 IsAim:%s ", tostring(self.IsAim))
  if not self.InputSystemModule then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    self:SetShowSkillsButton(true)
    self:AimSwitch(not self.IsAim)
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedStart 2 IsAim:%s ", tostring(self.IsAim))
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedMove()
  self.HasMoved = true
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedMove IsAim:%s HasMoved:%s ", tostring(self.IsAim), tostring(self.HasMoved))
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedEnd()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedEnd IsAim:%s HasMoved:%s ", tostring(self.IsAim), tostring(self.HasMoved))
  self:SetShowSkillsButton(false)
  if self.IsAim and self.HasMoved then
    self:AimSwitch(false)
  end
  if self.HasMoved then
    self.HasMoved = false
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_Aim:OnTouchedEnd IsAim:%s HasMoved:%s ", tostring(self.IsAim), tostring(self.HasMoved))
end

function c_UMG_MobileOperation_TrainCarBattle_Aim:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj and FromStateObj.EWS
  if FromWorldState ~= UE.EWorldState.EWS_Fight then
    self:SetShowSkillsButton(false)
    self:AimSwitch(false)
  end
end

return c_UMG_MobileOperation_TrainCarBattle_Aim
