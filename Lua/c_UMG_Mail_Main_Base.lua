local c_UMG_Mail_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Mail_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Mail_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Mail_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Mail_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Mail_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Mail_Main_Base
