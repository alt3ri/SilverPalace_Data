local c_UMG_CharacterEquipment_CraftMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_CraftMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CraftTabs_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Refine_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Enchant_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_PropList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CoreEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Exhibit_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BaseEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Info_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_CraftMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_CraftMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_CraftMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_CraftMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_CraftMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_CraftMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_CraftMain_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterEquipment_CraftMain_Base
