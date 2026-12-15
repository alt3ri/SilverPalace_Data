local c_UMG_LetterUI_Anonymous = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_LetterUI_Anonymous:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tex_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LetterUISystem = self:GetSubModuleSystem("LetterUI")
  self.OpenTimerHandle = nil
  self.bIsPlayingOpen = false
  self.bVisible = false
  self.OpenFinishedOwner = nil
  self.OpenFinishedCallback = nil
end

function c_UMG_LetterUI_Anonymous:OnUnInitialize()
  self:ClearOpenAnimationState()
  self:SetOpenFinishedCallback(nil, nil)
end

function c_UMG_LetterUI_Anonymous:OnShow()
  self:SetVisibility(self.bVisible == true)
end

function c_UMG_LetterUI_Anonymous:OnHidden()
  self:ClearOpenAnimationState()
end

function c_UMG_LetterUI_Anonymous:SetOpenFinishedCallback(Owner, Callback)
  self.OpenFinishedOwner = Owner
  self.OpenFinishedCallback = Callback
end

function c_UMG_LetterUI_Anonymous:SetVisibility(Visibility)
  self.bVisible = true == Visibility
  local Vis = self.bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Vis)
end

function c_UMG_LetterUI_Anonymous:ShowLetter(bPlayInAnimation)
  if not self.LetterUISystem.CurrentLetterId then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Tex_Describe_Text", 1980500017)
  self:StartOpenReminder()
  if bPlayInAnimation then
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_LetterUI_Anonymous:HideLetter()
  self:ClearOpenAnimationState()
end

function c_UMG_LetterUI_Anonymous:ClearOpenTimer()
  if self.OpenTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.OpenTimerHandle)
  end
  self.OpenTimerHandle = nil
end

function c_UMG_LetterUI_Anonymous:ClearOpenAnimationState()
  self:ClearOpenTimer()
  self.bIsPlayingOpen = false
  local WidgetBP = self.WidgetBP
  if WidgetBP and WidgetBP:IsValid() then
    WidgetBP.Btn_ClickArea:SetIsEnabled(true)
    WidgetBP:StopAnimation(WidgetBP.Common_In)
    WidgetBP:StopAnimation(WidgetBP.Open_Remind_Loop)
    WidgetBP:StopAnimation(WidgetBP.Letter_Open)
  end
end

function c_UMG_LetterUI_Anonymous:StartOpenReminder()
  self:ClearOpenAnimationState()
  self.WidgetBP.Btn_ClickArea:SetIsEnabled(true)
  self.WidgetBP:SetAnimationCurrentTime(self.WidgetBP.Letter_Open, 0)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Open_Remind_Loop, 0, 0)
end

function c_UMG_LetterUI_Anonymous:OnOpenAnimationFinished()
  local LetterId = self.LetterUISystem.CurrentLetterId
  self:ClearOpenAnimationState()
  if LetterId and self.OpenFinishedOwner and self.OpenFinishedCallback then
    self.OpenFinishedCallback(self.OpenFinishedOwner, LetterId)
  end
end

function c_UMG_LetterUI_Anonymous:PlayOpenAnimation()
  if self.bIsPlayingOpen or not self.LetterUISystem.CurrentLetterId then
    return
  end
  self.bIsPlayingOpen = true
  self.WidgetBP.Btn_ClickArea:SetIsEnabled(false)
  self.WidgetBP:StopAnimation(self.WidgetBP.Open_Remind_Loop)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Letter_Open)
  local Duration = self.WidgetBP.Letter_Open:GetEndTime() or 0
  if Duration > 0 and self.ViewModel then
    self:ClearOpenTimer()
    self.OpenTimerHandle = self.ViewModel:StartTimer_Callback(Duration, self, self.OnOpenAnimationFinished, {})
  else
    self:OnOpenAnimationFinished()
  end
end

function c_UMG_LetterUI_Anonymous:BindEvent_Btn_ClickArea_OnClicked()
  self:PlayOpenAnimation()
end

return c_UMG_LetterUI_Anonymous
