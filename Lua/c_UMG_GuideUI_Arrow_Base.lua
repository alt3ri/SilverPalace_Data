local c_UMG_GuideUI_Arrow_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_Arrow_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SizeBox_Arrow_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_Arrow_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Arrow_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Arrow_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Arrow_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Arrow_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_Arrow_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Arrow_Base:OnHidden Please override this function on Controller")
end

return c_UMG_GuideUI_Arrow_Base
