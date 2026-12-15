local c_UMG_DetectiveGuide_DailyActive_Main_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PB_Active_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    PB_Active_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Active_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Active_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_DailyNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_DailyActive_Main_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_DetectiveGuide_DailyActive_Main_V2_Base
