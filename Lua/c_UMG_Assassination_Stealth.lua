local c_UMG_Assassination_Stealth = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")

function c_UMG_Assassination_Stealth:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HandleKey_Execute_PC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Execute_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self.AssassinateBeginDelegateID = nil
  self.bExecutionAnimationPlaying = false
  self:RegisterAssassinateBeginDelegate()
  self:InitWidget()
end

function c_UMG_Assassination_Stealth:OnUnInitialize()
  self:UnRegisterAssassinateBeginDelegate()
end

function c_UMG_Assassination_Stealth:OnShow()
end

function c_UMG_Assassination_Stealth:OnHidden()
  self:StopExecutionAnimation()
end

function c_UMG_Assassination_Stealth:InitWidget()
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Execute_PC_Text", 1000012151)
  self:SetWidgetLuaBindingValue("HandleKey_Execute_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Assassination_Stealth:RegisterAssassinateBeginDelegate()
  local StealthTakedownSubModule = self.ParentSubModule:GetOtherSubModule("StealthTakedown")
  if StealthTakedownSubModule and not self.AssassinateBeginDelegateID then
    if StealthTakedownSubModule:IsCurrentAssassnateNPCIDAlreadyShowAssassinationMark() then
      local ExecutionAnimPlayedState = StealthTakedownSubModule:GetAssassinationMarkWidgetExecutionWidgetAnimPlayedByNPCInstanceID(self.PointID)
      if true == ExecutionAnimPlayedState then
        self:Execution_OnAnimationEnd()
      else
        self:OnAssassinateBegin()
      end
    else
      self.AssassinateBeginDelegateID = StealthTakedownSubModule:RegisterAssassinateBegin(self, self.OnAssassinateBegin)
    end
  end
end

function c_UMG_Assassination_Stealth:UnRegisterAssassinateBeginDelegate()
  local StealthTakedownSubModule = self.ParentSubModule:GetOtherSubModule("StealthTakedown")
  if StealthTakedownSubModule and self.AssassinateBeginDelegateID then
    StealthTakedownSubModule:UnRegisterAssassinateBegin(self.AssassinateBeginDelegateID)
  end
end

function c_UMG_Assassination_Stealth:OnAssassinateBegin(MonsterNPCId)
  self:PlayExecutionAnimation()
  self:UnRegisterAssassinateBeginDelegate()
end

function c_UMG_Assassination_Stealth:PlayExecutionAnimation()
  self.bExecutionAnimationPlaying = true
  self:PlayAnimation("Execution", 0, 1, 0, 1)
  local StealthTakedownSubModule = self.ParentSubModule:GetOtherSubModule("StealthTakedown")
  if StealthTakedownSubModule then
    StealthTakedownSubModule:MarkAssassinationWidgetExecutionAnimationPlayed(self.PointID)
  end
end

function c_UMG_Assassination_Stealth:StopExecutionAnimation()
  if not self.bExecutionAnimationPlaying then
    return
  end
  self:StopAnimation("Execution")
  self:Execution_OnAnimationEnd()
end

function c_UMG_Assassination_Stealth:Execution_OnAnimationEnd()
  self.bExecutionAnimationPlaying = false
  self:SetWidgetLuaBindingValue("Panel_Visibility", UE.ESlateVisibility.Collapsed)
end

return c_UMG_Assassination_Stealth
