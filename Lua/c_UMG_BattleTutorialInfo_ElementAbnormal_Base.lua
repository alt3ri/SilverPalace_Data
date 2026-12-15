local c_UMG_BattleTutorialInfo_ElementAbnormal_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Element_Gravity_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Gravity_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Gravity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Corrosion_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Corrosion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Fire_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Fire_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Radiation_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Radiation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Thunder_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Thunder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Ice_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Ice_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Burst_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Burst_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Silver_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_130_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BattleTutorialInfo_ElementAbnormal_Base
