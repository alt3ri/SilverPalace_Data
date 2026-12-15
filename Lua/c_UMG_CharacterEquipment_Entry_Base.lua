local c_UMG_CharacterEquipment_Entry_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_Entry_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Smear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Divider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SW_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Entry_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Entry_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Entry_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Entry_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Entry_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterEquipment_Entry_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Entry_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterEquipment_Entry_Base
