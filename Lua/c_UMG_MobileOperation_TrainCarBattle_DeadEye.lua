local c_UMG_MobileOperation_TrainCarBattle_DeadEye = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")

function c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  if self.WidgetBP.Skills_Button and self.WidgetBP.Skills_Button.Button_HeadItem then
    _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnInitialize bind Click")
    self.TouchEventBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Skills_Button.Button_HeadItem.OnClicked, self, self.BindEvent_BtnClickArea_OnClick)
  end
  if self.WidgetBP.GenericTouchWidget then
    self.WidgetBP.GenericTouchWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.bDeadEye = false
  local TrainCarBattleUIModule = self:GetOtherSubModule("TrainCarBattleUI")
  if TrainCarBattleUIModule then
    self.TrainCarBattleUISystem = TrainCarBattleUIModule.SubSystems.TrainCarBattleUISystem
  else
    _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnInitialize TrainCarBattleUIModule is nil")
  end
  if self.TrainCarBattleUISystem then
    self.OnDeadEyeChangedHandle = self.TrainCarBattleUISystem:RegisterOnDeadEyeChanged(self, self.OnDeadEyeChanged)
  else
    _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnInitialize TrainCarBattleUISystem is nil")
  end
end

function c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnUnInitialize()
  if self.TouchEventBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchEventBindID)
    self.TouchEventBindID = nil
  end
  self.bDeadEye = false
  self:AimSwitch(false)
  if self.OnDeadEyeChangedHandle then
    self.TrainCarBattleUISystem:UnRegisterOnDeadEyeChanged(self.OnDeadEyeChangedHandle)
    self.OnDeadEyeChangedHandle = nil
  end
end

function c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnDeadEyeChanged(bDeadEye)
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:OnDeadEyeChanged bDeadEye:%s ", tostring(bDeadEye))
  self:AimSwitch(bDeadEye)
end

function c_UMG_MobileOperation_TrainCarBattle_DeadEye:BindEvent_BtnClickArea_OnClick()
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:BindEvent_BtnClickArea_OnClick")
  self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_E, 1, 1, true, UE.ESPInputTriggerType.Pressed)
end

function c_UMG_MobileOperation_TrainCarBattle_DeadEye:AimSwitch(bDeadEye)
  _SP.Logger.LogWithGFrameNumber("c_UMG_MobileOperation_TrainCarBattle_DeadEye:AimSwitch bDeadEye:%s ", tostring(bDeadEye))
  self.bDeadEye = bDeadEye
  if self.bDeadEye then
    if self.WidgetBP.Skills_Loops then
      self.WidgetBP.Skills_Loops:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Skills_Loops:PlayAnimation(self.WidgetBP.Skills_Loops.Common_In)
    end
  elseif self.WidgetBP.Skills_Loops then
    self.WidgetBP.Skills_Loops:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_MobileOperation_TrainCarBattle_DeadEye
