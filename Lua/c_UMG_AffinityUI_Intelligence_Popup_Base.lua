local c_UMG_AffinityUI_Intelligence_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Intelligence_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Intelligence_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_Intelligence_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_Intelligence_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_Popup_Base:OnHidden Please override this function on Controller")
end

return c_UMG_AffinityUI_Intelligence_Popup_Base
