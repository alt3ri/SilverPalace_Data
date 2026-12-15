local c_UMG_CharacterMotive_Popup_EmpathyLink = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Popup_EmpathyLink:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Class_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Class_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self:SetWidgetLuaBindingLocalizedText("CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text", 1000002004)
end

function c_UMG_CharacterMotive_Popup_EmpathyLink:OnUnInitialize()
end

function c_UMG_CharacterMotive_Popup_EmpathyLink:OnShow()
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1900999014)
  self.WidgetBinding.CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900039)
  self.ParentSubModule:OnRefineUpResultOpen()
end

function c_UMG_CharacterMotive_Popup_EmpathyLink:OnShowMotiveRefineUp(motiveUniqueID, curMotiveRefine, oldMotiveRefine)
  self.ViewModel:OpenWidget(self.WidgetName)
  self:SetWidgetLuaBindingValue("Text_Level_2_Text", curMotiveRefine)
  self:SetWidgetLuaBindingValue("Text_Level_1_Text", oldMotiveRefine)
  self:SetWidgetLuaBindingValue("Text_Class_1_Text", _SP.MultiLanguageManager:GetLanguageTransData(1019900108))
  self:SetWidgetLuaBindingValue("Text_Class_2_Text", _SP.MultiLanguageManager:GetLanguageTransData(1019900108))
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(motiveUniqueID)
  if nil == motiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink: MotiveData not found by unique id = %s", tostring(motiveUniqueID))
    return
  end
  local Des, desParams = self.PlayerDetailDataModule:GetMotiveEffectDescByTableIDAndRefine(motiveData.ID, curMotiveRefine)
  local text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900043), curMotiveRefine)
  local text1 = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(Des), table.unpack(desParams))
  self:SetWidgetLuaBindingValue("Text_Description_Text", text .. text1)
end

function c_UMG_CharacterMotive_Popup_EmpathyLink:OnHidden()
  self.ParentSubModule:OnRefineUpResultClose()
end

function c_UMG_CharacterMotive_Popup_EmpathyLink:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_Popup_EmpathyLink
