local c_UMG_CharacterEquipment_Enchant_CharSelect_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Filter_WBP_Common_Filter_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Filter_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharEquip_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Btn_Click_0_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Btn_Click_0_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant_CharSelect_Base:BindEvent_Filter_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Enchant_CharSelect_Base
