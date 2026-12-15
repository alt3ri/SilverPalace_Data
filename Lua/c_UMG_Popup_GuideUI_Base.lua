local c_UMG_Popup_GuideUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_GuideUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_NewBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommonPopup_OldBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommonPopup_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Popup_GuideUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_GuideUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_GuideUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_GuideUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_GuideUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_GuideUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_GuideUI_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Popup_GuideUI_Base
