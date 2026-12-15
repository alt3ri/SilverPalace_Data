local c_UMG_Intelligence_Center_Construction_Revenue_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Construction_Revenue_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Revenue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VX_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Construction_Revenue_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Construction_Revenue_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Construction_Revenue_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Construction_Revenue_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Construction_Revenue_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Construction_Revenue_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Construction_Revenue_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Construction_Revenue_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Construction_Revenue_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Construction_Revenue_Base
