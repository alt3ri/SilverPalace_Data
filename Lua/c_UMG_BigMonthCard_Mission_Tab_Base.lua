local c_UMG_BigMonthCard_Mission_Tab_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Mission_Tab_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_TitleSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TitleNoSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeNoSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_NoSl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Sl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Tab_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Tab_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Tab_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Tab_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Tab_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Tab_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Tab_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_Mission_Tab_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Tab_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_BigMonthCard_Mission_Tab_Base
