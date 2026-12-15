local c_UMG_NewsPaper_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NewsPaper_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Tips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_Tips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Tips_Base:OnShow Please override this function on Controller")
end

function c_UMG_NewsPaper_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Tips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_NewsPaper_Tips_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Tips_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_NewsPaper_Tips_Base
