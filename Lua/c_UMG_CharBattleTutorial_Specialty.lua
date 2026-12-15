local c_UMG_CharBattleTutorial_Specialty = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharBattleTutorial_Specialty:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Uncompleted_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_CharBattleTutorial_Specialty:OnUnInitialize()
end

function c_UMG_CharBattleTutorial_Specialty:OnShow()
end

function c_UMG_CharBattleTutorial_Specialty:OnHidden()
end

function c_UMG_CharBattleTutorial_Specialty:UpdateProgress(CurrentProgress, TargetTypeParam)
  self:SetWidgetLuaBindingValue("Text_Number_Text", CurrentProgress .. "/" .. TargetTypeParam)
  if CurrentProgress == TargetTypeParam then
    self:SetWidgetLuaBindingValue("CP_Uncompleted_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CP_Complete_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:PlayAnimation("Complete")
  else
    self:SetWidgetLuaBindingValue("CP_Uncompleted_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CP_Complete_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharBattleTutorial_Specialty:UpdateDescText(QuestDescText)
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", QuestDescText)
end

return c_UMG_CharBattleTutorial_Specialty
