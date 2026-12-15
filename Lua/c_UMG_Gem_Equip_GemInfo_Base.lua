local c_UMG_Gem_Equip_GemInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_GemInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CostTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CostTipVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NotHasGemTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoBtnState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EquipBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoBtnOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    UnEquipBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OperateName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLimitTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDescTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemSourceTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDescVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GemLimitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoShowIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InfoNoShowTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoAttributeVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoAttributeVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoAttributeTxt1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoAttributeTxt2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoCharEquipVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoCharEquipTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_SourceTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_GemInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gem_Equip_GemInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gem_Equip_GemInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Gem_Equip_GemInfo_Base:BindEvent_UMG_Common_Button_Equip_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:BindEvent_UMG_Common_Button_Equip_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Gem_Equip_GemInfo_Base:BindEvent_UMG_Common_Button_UnInstall_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo_Base:BindEvent_UMG_Common_Button_UnInstall_Button_OnClicked Please override this function on Controller")
end

return c_UMG_Gem_Equip_GemInfo_Base
