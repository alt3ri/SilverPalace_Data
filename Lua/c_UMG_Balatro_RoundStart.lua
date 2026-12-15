local c_UMG_Balatro_RoundStart = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_RoundStart:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Click_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Click_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Click_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Round_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Round_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Round_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Round_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Round_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Round_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Round_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Round_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Round_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Nightmare_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Nightmare_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Nightmare_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_Balatro_RoundStart:OnUnInitialize()
end

function c_UMG_Balatro_RoundStart:OnShow()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  self._isPerformance = dataSystem and dataSystem._performanceMode or false
  self:_RefreshUI()
end

function c_UMG_Balatro_RoundStart:OnHidden()
end

function c_UMG_Balatro_RoundStart:_RefreshUI()
  local dataSystem = self.ParentSubModule.DataSystem
  local levelId = dataSystem:GetCurrentLevelId()
  local currentRound = dataSystem:GetCurrentRoundIndex() or 1
  local segmentInfo = dataSystem:GetCurrentRoundSegmentInfo()
  self.WidgetBinding.Text_Round_Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.RichTextFormat.RoundProgress), segmentInfo.segmentRound, segmentInfo.segmentTotal)
  local hellStart = 0
  if dataSystem.GetPVELevelRow then
    local levelRow = dataSystem:GetPVELevelRow(levelId)
    hellStart = levelRow and levelRow.HellStartRoundIndex or 0
  end
  if hellStart > 0 and currentRound >= hellStart then
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.Collapsed
  end
  if self.WidgetBP.Nightmare and self.WidgetBP.Nightmare.Text_Nightmare then
    self.WidgetBP.Nightmare.Text_Nightmare:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000159))
  end
  if self._isPerformance then
    self.WidgetBinding.Btn_Click_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_RoundStart:BindEvent_Btn_Click_OnClicked()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if dataSystem then
    dataSystem:OnRoundStartContinue()
  end
end

return c_UMG_Balatro_RoundStart
