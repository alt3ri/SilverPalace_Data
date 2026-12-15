local c_UMG_CharacterTutorial_ToastTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TutorialStateTransMap = {
  TutorialStart = 1863000001,
  TutorialEnd = 1863000002,
  BattleStart = 1863000003,
  BattleEnd = 1863000004
}
local TutorialStateAnimMap = {
  TutorialStart = "Start_In",
  TutorialEnd = "Complete_In",
  BattleStart = "Start_In",
  BattleEnd = "Complete_In"
}

function c_UMG_CharacterTutorial_ToastTutorial:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Teaching_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterTutorialUISystem
  self.CombatTutorialUISystem = self.ParentSubModule.SubSystems.CombatTutorialUISystem
  self.bIsCombatTutorial = false
end

function c_UMG_CharacterTutorial_ToastTutorial:OnUnInitialize()
end

function c_UMG_CharacterTutorial_ToastTutorial:OnShow()
  if not self.bIsCombatTutorial then
    self:InitStaticTrans()
    local AnimName = TutorialStateAnimMap[self.UISystem.TutorialState]
    if AnimName then
      self.WidgetBP:StopAllAnimations()
      self:PlayAnimation(AnimName)
    end
    self.UISystem:UpdateToastActive(true)
  else
    local TutorialStateTransID = self.CombatTutorialUISystem.bFinished and TutorialStateTransMap.TutorialEnd or TutorialStateTransMap.TutorialStart
    self:InitStaticTrans(TutorialStateTransID)
    local AnimName = self.CombatTutorialUISystem.bFinished and TutorialStateAnimMap.TutorialEnd or TutorialStateAnimMap.TutorialStart
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimation(AnimName)
  end
end

function c_UMG_CharacterTutorial_ToastTutorial:InitStaticTrans(ParamTransID)
  local transID = TutorialStateTransMap[self.UISystem.TutorialState] or ParamTransID
  if transID then
    self:SetWidgetLuaBindingLocalizedText("Text_Teaching_Text", transID)
  else
    self:SetWidgetLuaBindingValue("Text_Teaching_Text", "")
  end
end

function c_UMG_CharacterTutorial_ToastTutorial:OnHidden()
  self.UISystem:UpdateToastActive(false)
end

function c_UMG_CharacterTutorial_ToastTutorial:Start_In_OnAnimationEnd()
  self:PlayAnimation("Start_Out")
end

function c_UMG_CharacterTutorial_ToastTutorial:Start_Out_OnAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterTutorial_ToastTutorial:Complete_In_OnAnimationEnd()
  self:PlayAnimation("Complete_Out")
end

function c_UMG_CharacterTutorial_ToastTutorial:Complete_Out_OnAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterTutorial_ToastTutorial:SetTutorialType(bIsCombatTutorial)
  self.bIsCombatTutorial = bIsCombatTutorial
end

return c_UMG_CharacterTutorial_ToastTutorial
