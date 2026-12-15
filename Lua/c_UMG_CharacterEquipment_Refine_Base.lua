local c_UMG_CharacterEquipment_Refine_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Refine_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CostMoney_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Enhance_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MaterialList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitedText_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharEquip_IntroTitle_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharEquip_IntroTitle_New_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharEquip_IntroTitle_New_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Refine_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Refine_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Refine_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Refine_Base:BindEvent_Btn_Enhance_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:BindEvent_Btn_Enhance_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Refine_Base:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine_Base:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Refine_Base
