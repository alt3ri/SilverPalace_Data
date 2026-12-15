local c_UMG_Common_Btn_Home_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Btn_Home_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_Home_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_Btn_Home_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Btn_Home_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_Home_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Btn_Home_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_Home_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Btn_Home_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_Home_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Btn_Home_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Btn_Home_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_Common_Btn_Home_Base
