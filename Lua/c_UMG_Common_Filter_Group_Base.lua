local c_UMG_Common_Filter_Group_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Filter_Group_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Size_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WBP_Common_Reverse_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WBP_Common_Reverse_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Filter_Group_Base:BindEvent_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Common_Filter_Group_Base
