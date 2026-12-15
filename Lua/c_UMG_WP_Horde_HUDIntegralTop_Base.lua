local c_UMG_WP_Horde_HUDIntegralTop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_Horde_HUDIntegralTop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Main_TextStartAnim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Main_BoxStartAnimVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_BoxScoreVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_ScoreTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_Horde_HUDIntegralTop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_Horde_HUDIntegralTop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_Horde_HUDIntegralTop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_Horde_HUDIntegralTop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_Horde_HUDIntegralTop_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_Horde_HUDIntegralTop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_Horde_HUDIntegralTop_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_Horde_HUDIntegralTop_Base
