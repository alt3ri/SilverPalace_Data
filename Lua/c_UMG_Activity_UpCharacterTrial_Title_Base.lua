local c_UMG_Activity_UpCharacterTrial_Title_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_UpCharacterTrial_Title_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PoolDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Avatar_List_List_Avatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Avatar_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_UpCharacterTrial_Title_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_UpCharacterTrial_Title_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_UpCharacterTrial_Title_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Title_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Activity_UpCharacterTrial_Title_Base
