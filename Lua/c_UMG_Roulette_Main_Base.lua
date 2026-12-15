local c_UMG_Roulette_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Roulette_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CenterTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    IconColor_01 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_02 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_03 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_04 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_05 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_06 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_07 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IconColor_08 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Vis_Icon_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CenterTips_Shortcutkey = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CenterTips_Shortcutkey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OperationTips_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:BindEvent_Button_Center_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:BindEvent_Button_Center_OnHovered Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:BindEvent_Button_Center_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:BindEvent_Button_Center_OnUnhovered Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:BindEvent_Button_Overlay_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:BindEvent_Button_Overlay_OnHovered Please override this function on Controller")
end

function c_UMG_Roulette_Main_Base:BindEvent_Button_Overlay_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Roulette_Main_Base:BindEvent_Button_Overlay_OnUnhovered Please override this function on Controller")
end

return c_UMG_Roulette_Main_Base
