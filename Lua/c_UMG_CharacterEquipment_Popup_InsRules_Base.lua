local c_UMG_CharacterEquipment_Popup_InsRules_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Popup_InsRules_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PopupTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnConfirm_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PropRarity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UpperLimit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnSwitch_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BtnCloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Popup_ButtonTip_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Popup_ButtonTip_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Popup_ButtonTip_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_Popup_ButtonTip_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_FilterList_Cell_UMG_Common_Btn_Switch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Popup_InsRules_Base:BindEvent_UMG_FilterList_Cell_UMG_Common_Btn_Switch_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Popup_InsRules_Base
