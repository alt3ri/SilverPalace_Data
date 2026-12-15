local c_UMG_Task_Notification_Popup_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Task_Notification_Popup_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TaskState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Task_Notification_Popup_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Task_Notification_Popup_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Task_Notification_Popup_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Task_Notification_Popup_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Task_Notification_Popup_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Task_Notification_Popup_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Task_Notification_Popup_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Task_Notification_Popup_V2_Base
