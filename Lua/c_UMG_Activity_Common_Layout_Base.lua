local c_UMG_Activity_Common_Layout_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_Layout_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Button_Long_Gold_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Button_Long_Gold_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_Layout_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_Layout_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Common_Layout_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Common_Layout_Base:BindEvent_UMG_Common_Button_Long_Gold_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_Layout_Base:BindEvent_UMG_Common_Button_Long_Gold_Button_OnClicked Please override this function on Controller")
end

return c_UMG_Activity_Common_Layout_Base
