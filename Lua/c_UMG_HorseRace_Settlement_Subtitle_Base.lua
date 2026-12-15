local c_UMG_HorseRace_Settlement_Subtitle_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Settlement_Subtitle_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Name_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_TimeScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_TimeScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NewRecord_Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NewRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Name_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Best_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_BestScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Subtitle_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Subtitle_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Subtitle_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Subtitle_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Subtitle_Base:OnShow Please override this function on Controller")
end

function c_UMG_HorseRace_Settlement_Subtitle_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Subtitle_Base:OnHidden Please override this function on Controller")
end

return c_UMG_HorseRace_Settlement_Subtitle_Base
