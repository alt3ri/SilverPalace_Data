local c_UMG_DetectiveGuide_WantedPoster_New_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTextBlock_ProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Grade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_MaxPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_CurPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_New_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DetectiveGuide_WantedPoster_New_New_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuide_WantedPoster_New_New_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_DetectiveGuide_WantedPoster_New_New_Base
