local c_UMG_Popup_PropsTipsV2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_PropsTipsV2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemPopup_Icon_SW_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemPopup_Icon_Icon_Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_QuantityTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Quantity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_ItemType_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemTarget_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Character_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Basic_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Consumable_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Equipment_Core_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Equipment_Core_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Equipment_Core_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveId_Motive_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Motive_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Motive_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipSkill_Equipment_Core_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Equipment_Core_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveEffect_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveId_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEffect_Equipment_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FoodEffect_Consumable_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Character_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Basic_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemTarget_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Consumable_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Equipment_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Equipment_Core_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AttrUniFallView_Motive_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPopup_Icon_Overlay_CharEquipment_Refine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Preview_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Preview_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Popup_PropsTipsV2_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_PropsTipsV2_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Popup_PropsTipsV2_Base
