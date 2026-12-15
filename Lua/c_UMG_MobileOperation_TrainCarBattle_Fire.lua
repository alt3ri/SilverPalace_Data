local c_UMG_MobileOperation_TrainCarBattle_Fire = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnInitialize()
  self:OnInitialize_Base()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnUnInitialize()
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  self.SendLogicKey = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:SetShowSkillsButton(false)
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnFastCoreTick(DeltaTime)
  if self.SendLogicKey and self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Pressed)
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnTouchedStart()
  if not self.InputSystemModule then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_Mouse0, 1, 1, true, UE.ESPInputTriggerType.Pressed)
    self:SetShowSkillsButton(true)
    if self.CoreTickHandle == nil then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
    end
    self.SendLogicKey = true
  end
end

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnTouchedEnd()
  self.SendLogicKey = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:SetShowSkillsButton(false)
end

function c_UMG_MobileOperation_TrainCarBattle_Fire:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj and FromStateObj.EWS
  if FromWorldState ~= UE.EWorldState.EWS_Fight then
    self.SendLogicKey = false
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
    self:SetShowSkillsButton(false)
  end
end

return c_UMG_MobileOperation_TrainCarBattle_Fire
