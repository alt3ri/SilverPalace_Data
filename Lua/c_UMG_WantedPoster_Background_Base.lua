local c_UMG_WantedPoster_Background_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WantedPoster_Background_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Refresh_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Refresh_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Refresh_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RefreshCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_BgMask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Refresh_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WantedPoster_Background_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WantedPoster_Background_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:OnShow Please override this function on Controller")
end

function c_UMG_WantedPoster_Background_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WantedPoster_Background_Base:BindEvent_Btn_Refresh_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:BindEvent_Btn_Refresh_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WantedPoster_Background_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WantedPoster_Background_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WantedPoster_Background_Base
