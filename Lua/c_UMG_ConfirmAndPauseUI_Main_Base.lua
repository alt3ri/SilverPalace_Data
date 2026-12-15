local c_UMG_ConfirmAndPauseUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Info_SPRich_Info_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ConfirmAndPauseUI_Toast_Disabled_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ConfirmAndPauseUI_Toast_Disabled_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_Main_Base:BindEvent_UMG_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:BindEvent_UMG_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_Main_Base:BindEvent_UMG_Info_Btn_Info_Cilck_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_Main_Base:BindEvent_UMG_Info_Btn_Info_Cilck_OnClicked Please override this function on Controller")
end

return c_UMG_ConfirmAndPauseUI_Main_Base
