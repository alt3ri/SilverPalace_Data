local c_UMG_Common_ItemTooltip_Equipment_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_Equipment_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Part_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemState_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_Equipment_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemTooltip_Equipment_Base
