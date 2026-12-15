local c_UMG_GuideUI_Toast_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_Toast_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ToastPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ToastText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Success_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_Base:OnHidden Please override this function on Controller")
end

return c_UMG_GuideUI_Toast_Base
