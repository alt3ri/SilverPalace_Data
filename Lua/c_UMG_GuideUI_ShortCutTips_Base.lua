local c_UMG_GuideUI_ShortCutTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_ShortCutTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ShortcutPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ShortcutContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutButtonText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShortcutSkipTextVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_ShortCutTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_ShortCutTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_ShortCutTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_ShortCutTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_ShortCutTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_ShortCutTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_ShortCutTips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GuideUI_ShortCutTips_Base:BindEvent_Button_ShortCut_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GuideUI_ShortCutTips_Base:BindEvent_Button_ShortCut_OnClicked Please override this function on Controller")
end

return c_UMG_GuideUI_ShortCutTips_Base
