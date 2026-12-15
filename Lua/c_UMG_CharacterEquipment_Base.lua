local c_UMG_CharacterEquipment_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BtnChange_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_OneClickAssembly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_OneClickAssembly_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Btn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Equip_Core_SizeBox_Story_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_OneClickAssembly_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_OneClickAssembly_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NoEffect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:BindEvent_BtnChange_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:BindEvent_BtnChange_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:BindEvent_Btn_OneClickAssembly_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:BindEvent_Btn_OneClickAssembly_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Base:BindEvent_Info_Btn_Btn_AttrDetails_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Base:BindEvent_Info_Btn_Btn_AttrDetails_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Base
