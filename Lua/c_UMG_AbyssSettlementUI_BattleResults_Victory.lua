local c_UMG_AbyssSettlementUI_BattleResults_Victory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssSettlementUI_BattleResults_Victory:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Leave_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Leave_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_1_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_2_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_3_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.UMG_BattleResults_Title_Victory_Text_Title_Text = ""
  self.WidgetBinding.UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = ""
  self.WidgetBinding.Txt_Title_Text = ""
  self.WidgetBinding.Overlay_Start_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.StarRequirement_1_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_2_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_3_Txt_Requirement_Text = ""
  self.WidgetBinding.Btn_Leave_Text_Info_Text = ""
  self.WidgetBinding.Btn_Retry_Text_Info_Text = ""
  self.WidgetBinding.Btn_Continue_Text_Info_Text = ""
  self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Btn_Leave_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Continue_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", 1880000109)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", 1880000109)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1880000110)
  self:SetWidgetLuaBindingLocalizedText("Btn_Leave_Text_Info_Text", 1880000111)
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Text_Info_Text", 1880000112)
  self:SetWidgetLuaBindingLocalizedText("Btn_Continue_Text_Info_Text", 1880000113)
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.AbyssSettlementUISystem = self:GetSubModuleSystem("AbyssSettlementUI")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:OnUnInitialize()
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:OnShow()
  local TargetInfoList = self.AbyssSettlementUISystem:GetCurTargetInfoList()
  for index, TargetInfo in pairs(TargetInfoList) do
    self:SetWidgetLuaBindingLocalizedText("StarRequirement_" .. index .. "_Txt_Requirement_Text", TargetInfo.Desc)
    local Widget = self.WidgetBP["StarRequirement_" .. tostring(index)]
    if Widget then
      if TargetInfo.bFailed then
        Widget:WBPSetLight(false)
      else
        Widget:WBPSetLight(true)
      end
    end
  end
  if self.AbyssSettlementUISystem:IsLastLayer() then
    self.WidgetBinding.Overlay_Start_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Overlay_Start_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:OnHidden()
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:UpdateUI()
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:BindEvent_Btn_Leave_ButtonClickedEvent()
  self.AbyssSettlementUISystem:ExitCurAbyss()
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:BindEvent_Btn_Retry_ButtonClickedEvent()
  self.AbyssSettlementUISystem:RetryPlayAbyss()
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory:BindEvent_Btn_Continue_ButtonClickedEvent()
  self.AbyssSettlementUISystem:PlayNextLevel()
end

return c_UMG_AbyssSettlementUI_BattleResults_Victory
