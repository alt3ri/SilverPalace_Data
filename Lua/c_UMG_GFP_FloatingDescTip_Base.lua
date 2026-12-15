local c_UMG_GFP_FloatingDescTip_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GFP_FloatingDescTip_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Backgroud_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_MainTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MainTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SubTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SubTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Item_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GFP_FloatingDescTip_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GFP_FloatingDescTip_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GFP_FloatingDescTip_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GFP_FloatingDescTip_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GFP_FloatingDescTip_Base:OnShow Please override this function on Controller")
end

function c_UMG_GFP_FloatingDescTip_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GFP_FloatingDescTip_Base:OnHidden Please override this function on Controller")
end

return c_UMG_GFP_FloatingDescTip_Base
