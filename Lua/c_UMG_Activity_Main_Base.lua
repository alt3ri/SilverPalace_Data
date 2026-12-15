local c_UMG_Activity_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Activity_TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Activity_TabSwitch_SPTxt_Content_Left_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Activity_TabSwitch_SPTxt_Content_Right_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_MainPanel_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:BindEvent_UMG_Activity_TabSwitch_Btn_ClickArea_Left_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:BindEvent_UMG_Activity_TabSwitch_Btn_ClickArea_Left_OnClicked Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:BindEvent_UMG_Activity_TabSwitch_Btn_ClickArea_Right_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:BindEvent_UMG_Activity_TabSwitch_Btn_ClickArea_Right_OnClicked Please override this function on Controller")
end

function c_UMG_Activity_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Activity_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Activity_Main_Base
