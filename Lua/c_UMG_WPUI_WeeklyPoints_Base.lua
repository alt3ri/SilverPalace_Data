local c_UMG_WPUI_WeeklyPoints_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_WeeklyPoints_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WeeklyPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PointsProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaxPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_WeeklyPoints_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_WeeklyPoints_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_WeeklyPoints_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_WeeklyPoints_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WPUI_WeeklyPoints_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_WeeklyPoints_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

return c_UMG_WPUI_WeeklyPoints_Base
