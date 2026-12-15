local c_UMG_AbyssSettlementUI_BattleResults_Defeated = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BattleResults_DefeatedFrame_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BattleResults_DefeatedFrame_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_1_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_2_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_3_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Leave_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_FailedTips_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FailedTips_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextFailedTips_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_FailedTips_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextFailedTips_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Leave_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.BattleResults_DefeatedFrame_Text_Title_Text = ""
  self.WidgetBinding.BattleResults_DefeatedFrame_VX_Text_Title_Gow_Text = ""
  self.WidgetBinding.Txt_Title_Text = ""
  self.WidgetBinding.Panel_FailedTips_1_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_FailedTips_2_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_FailedTips_3_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.TextFailedTips_1_Text = ""
  self.WidgetBinding.TextFailedTips_2_Text = ""
  self.WidgetBinding.TextFailedTips_3_Text = ""
  self.WidgetBinding.StarRequirement_1_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_2_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_3_Txt_Requirement_Text = ""
  self.WidgetBinding.Btn_Leave_Text_Info_Text = ""
  self.WidgetBinding.Btn_Retry_Text_Info_Text = ""
  self:SetWidgetLuaBindingLocalizedText("BattleResults_DefeatedFrame_Text_Title_Text", 1880000114)
  self:SetWidgetLuaBindingLocalizedText("BattleResults_DefeatedFrame_VX_Text_Title_Gow_Text", 1880000109)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1880000115)
  self:SetWidgetLuaBindingLocalizedText("Btn_Leave_Text_Info_Text", 1880000116)
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Text_Info_Text", 1880000117)
  self:SetWidgetLuaBindingLocalizedText("Btn_Leave_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Key_Console_WBPText", 1000001003)
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  self.AbyssSettlementUISystem = self:GetSubModuleSystem("AbyssSettlementUI")
end

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:OnUnInitialize()
end

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:OnShow()
  local TargetInfoList = self.AbyssSettlementUISystem:GetCurTargetInfoList()
  for index, TargetInfo in pairs(TargetInfoList) do
    self:SetWidgetLuaBindingLocalizedText("StarRequirement_" .. index .. "_Txt_Requirement_Text", TargetInfo.Desc)
    local Widget = self.WidgetBP["StarRequirement_" .. tostring(index)]
    if Widget then
      Widget:WBPSetLight(false)
    end
  end
  local BuffDesc = self.AbyssSettlementUISystem:GetCurBuffDesc()
  if BuffDesc and type(BuffDesc) == "table" then
    for index, Desc in pairs(BuffDesc) do
      self:SetWidgetLuaBindingValue("Panel_FailedTips_" .. tostring(index) .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("TextFailedTips_" .. tostring(index) .. "_Text", Desc)
    end
  end
end

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:OnHidden()
end

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:BindEvent_Btn_Leave_ButtonClickedEvent()
  self.AbyssSettlementUISystem:ExitCurAbyss()
end

function c_UMG_AbyssSettlementUI_BattleResults_Defeated:BindEvent_Btn_Retry_ButtonClickedEvent()
  self.AbyssSettlementUISystem:RetryPlayAbyss()
end

return c_UMG_AbyssSettlementUI_BattleResults_Defeated
