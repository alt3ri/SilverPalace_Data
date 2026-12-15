local c_UMG_Intelligence_Center_Architecture_List_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Architecture_List_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Revenue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Output_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Collect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_List_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_List_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_List_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_List_Base:BindEvent_Btn_Go_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List_Base:BindEvent_Btn_Go_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Architecture_List_Base
