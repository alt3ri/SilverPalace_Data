local c_UMG_HUDCommon_TraceInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HUDCommon_TraceInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPRichTextBlock_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_HUDCommon_TraceInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HUDCommon_TraceInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HUDCommon_TraceInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HUDCommon_TraceInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HUDCommon_TraceInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_HUDCommon_TraceInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HUDCommon_TraceInfo_Base:OnHidden Please override this function on Controller")
end

return c_UMG_HUDCommon_TraceInfo_Base
