local c_UMG_NewsPaper_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NewsPaper_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Origin_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Origin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:BindEvent_UniFallView_Tag_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:BindEvent_UniFallView_Tag_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:BindEvent_UniFallView_Tag_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:BindEvent_UniFallView_Tag_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_NewsPaper_Popup_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_NewsPaper_Popup_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_NewsPaper_Popup_Base
