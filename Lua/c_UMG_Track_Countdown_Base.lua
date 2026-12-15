local c_UMG_Track_Countdown_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Track_Countdown_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Track_Countdown_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Track_Countdown_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Track_Countdown_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Track_Countdown_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Track_Countdown_Base:OnShow Please override this function on Controller")
end

function c_UMG_Track_Countdown_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Track_Countdown_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Track_Countdown_Base
