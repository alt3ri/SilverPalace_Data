local c_UMG_Activity_Task_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Task_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    NameBoard_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_HorizontalBox_Char_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameBoard_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Task_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Task_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Task_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Task_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Task_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Task_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Task_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Task_Main_Base:BindEvent_NameBoard_Btn_Preview_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Activity_Task_Main_Base:BindEvent_NameBoard_Btn_Preview_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Activity_Task_Main_Base
