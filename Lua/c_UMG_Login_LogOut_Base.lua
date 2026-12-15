local c_UMG_Login_LogOut_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_LogOut_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LoginLogOutQuitAndClearStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndClearDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndSaveStr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginLogOutQuitAndSaveDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LoginOut_Log_Reserve = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LoginOut_Log_Clean = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LoginLogOutTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Quit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:OnShow Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:BindEvent_Btn_Quit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:BindEvent_Btn_Quit_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:BindEvent_Btn_Cancel_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:BindEvent_Btn_Cancel_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:BindEvent_Button_Clean_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:BindEvent_Button_Clean_OnClicked Please override this function on Controller")
end

function c_UMG_Login_LogOut_Base:BindEvent_Button_Reserve_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Login_LogOut_Base:BindEvent_Button_Reserve_OnClicked Please override this function on Controller")
end

return c_UMG_Login_LogOut_Base
