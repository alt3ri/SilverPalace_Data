local c_UMG_CoffeeMake_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CoffeeMake_Time_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Time_Panel_AddTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CoffeeMake_Time_Txt_AddTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Time_Pro_Time_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CoffeeMake_Pro_List_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Pro_List_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CoffeeMake_Pro_List_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CoffeeMake_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CoffeeMake_Main_Base:BindEvent_Btn_Exit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:BindEvent_Btn_Exit_OnClicked Please override this function on Controller")
end

function c_UMG_CoffeeMake_Main_Base:BindEvent_UMG_CoffeeMake_Pro_List_Btn_Refresh_ButtonReleasedEvent()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main_Base:BindEvent_UMG_CoffeeMake_Pro_List_Btn_Refresh_ButtonReleasedEvent Please override this function on Controller")
end

return c_UMG_CoffeeMake_Main_Base
