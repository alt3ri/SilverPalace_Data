local c_UMG_HorseRace_Jump_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Jump_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Skills_Button_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Skills_Button_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Skills_Button_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Skills_Button_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_HorseRace_Jump_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Jump_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Jump_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Jump_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Jump_Base:OnShow Please override this function on Controller")
end

function c_UMG_HorseRace_Jump_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Jump_Base:OnHidden Please override this function on Controller")
end

return c_UMG_HorseRace_Jump_Base
