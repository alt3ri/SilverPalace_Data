local c_UMG_BigWorld_ProactiveTimeManagement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_ProactiveTimeManagement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_CurrentTimeConst = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeCurrent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeCurrentNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTargetConst = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTarget = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeTargetNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Collapsed = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Time_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Time_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Time_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Lock_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Change_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigWorld_ProactiveTimeManagement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigWorld_ProactiveTimeManagement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigWorld_ProactiveTimeManagement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigWorld_ProactiveTimeManagement_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigWorld_ProactiveTimeManagement_Base:BindEvent_Btn_Time_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement_Base:BindEvent_Btn_Time_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BigWorld_ProactiveTimeManagement_Base
