local c_UMG_MainMenu_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainMenu_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_WorldLevelTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_WorldLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExplainRichText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_PlayerLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_NowExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_MaxExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Exp_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_23_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Point_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_Exit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_Exit_OnClicked Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Btn_GetAwayFromStack_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Btn_GetAwayFromStack_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_MainMenu_New_Base:BindEvent_Button_Time_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MainMenu_New_Base:BindEvent_Button_Time_OnClicked Please override this function on Controller")
end

return c_UMG_MainMenu_New_Base
