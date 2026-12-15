local c_UMG_StoreUI_PassCombo_Button_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_PassCombo_Button_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_NameGo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Go_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NameGet_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Get_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Button_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Button_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Button_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Button_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Button_Base:OnShow Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Button_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Button_Base:OnHidden Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Button_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Button_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_StoreUI_PassCombo_Button_Base
