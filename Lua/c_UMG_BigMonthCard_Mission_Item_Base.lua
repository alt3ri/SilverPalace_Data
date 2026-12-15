local c_UMG_BigMonthCard_Mission_Item_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Mission_Item_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Detail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Go_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Get_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Get_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MissionNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Item_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Item_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Item_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Item_Base:BindEvent_Btn_Go_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:BindEvent_Btn_Go_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Item_Base:BindEvent_Btn_Get_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item_Base:BindEvent_Btn_Get_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BigMonthCard_Mission_Item_Base
