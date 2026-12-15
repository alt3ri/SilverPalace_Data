local c_UMG_PhotoUI_SidePopup_L_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_SidePopup_L_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Set_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Discard_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_SidePopup_L_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_SidePopup_L_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:OnShow Please override this function on Controller")
end

function c_UMG_PhotoUI_SidePopup_L_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_Btn_Discard_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_Btn_Discard_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_PhotoUI_SidePopup_L_Base
