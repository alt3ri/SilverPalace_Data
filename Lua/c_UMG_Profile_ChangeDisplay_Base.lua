local c_UMG_Profile_ChangeDisplay_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_ChangeDisplay_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Current_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Current_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SidePopup_CharTop_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Profile_ChangeDisplay_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Profile_ChangeDisplay_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:OnShow Please override this function on Controller")
end

function c_UMG_Profile_ChangeDisplay_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Profile_ChangeDisplay_Base:BindEvent_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:BindEvent_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_ChangeDisplay_Base:BindEvent_Btn_Current_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeDisplay_Base:BindEvent_Btn_Current_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Profile_ChangeDisplay_Base
