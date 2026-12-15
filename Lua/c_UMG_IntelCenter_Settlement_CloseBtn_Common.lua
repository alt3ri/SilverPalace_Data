local c_UMG_IntelCenter_Settlement_CloseBtn_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_CloseBtn_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common:OnUnInitialize()
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common:OnShow()
  local loc_ids = self.ParentSubModule.SubModuleConfig.LocIDs
  local loc_id = loc_ids.Settlement_ClosePrompt
  if nil ~= loc_id and loc_id > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", loc_id)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", loc_ids.Settlement_ClosePromptInputKey)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", loc_ids.Settlement_ClosePromptInputText)
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common:BindEvent_Btn_Close_OnClicked()
  local step = self:GetSettlementStep()
  if nil ~= step then
    step:OnButtonClicked("Close")
  end
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common:OnHidden()
end

return c_UMG_IntelCenter_Settlement_CloseBtn_Common
