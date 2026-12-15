local c_UMG_CharacterEquipment_Enchant_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Enchant_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RoleSelect_Btn_Switcher_BtnState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RoleSelect_Btn_Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RoleSelect_Btn_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleSelect_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reforge_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RoleSelect_Btn_Text_SelectedTitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Switch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Switch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RoleSelect_Btn_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:BindEvent_RoleSelect_Btn_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:BindEvent_RoleSelect_Btn_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:BindEvent_Btn_Reforge_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:BindEvent_Btn_Reforge_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_Base:BindEvent_RoleSelect_Btn_Btn_Chanage_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_Base:BindEvent_RoleSelect_Btn_Btn_Chanage_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Enchant_Base
