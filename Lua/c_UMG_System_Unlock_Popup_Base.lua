local c_UMG_System_Unlock_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_System_Unlock_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Open_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_System_Unlock_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_System_Unlock_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_System_Unlock_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_System_Unlock_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_System_Unlock_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_System_Unlock_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_System_Unlock_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_System_Unlock_Popup_Base:BindEvent_Btn_Skip_OnClicked()
  _SP.Logger.LogWarn("c_UMG_System_Unlock_Popup_Base:BindEvent_Btn_Skip_OnClicked Please override this function on Controller")
end

return c_UMG_System_Unlock_Popup_Base
