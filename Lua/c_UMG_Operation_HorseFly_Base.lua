local c_UMG_Operation_HorseFly_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Operation_HorseFly_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorseAirFly_Skills_Button_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseAirFly_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseAirFly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Skills_Button_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseGroundFly_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseGroundFly_Skills_Button_Skills_Combo_Image_press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorseAirFly_Skills_Button_Skills_Combo_Image_press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Operation_HorseFly_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Operation_HorseFly_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Operation_HorseFly_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Operation_HorseFly_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Operation_HorseFly_Base:OnShow Please override this function on Controller")
end

function c_UMG_Operation_HorseFly_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Operation_HorseFly_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Operation_HorseFly_Base
