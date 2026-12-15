local c_UMG_Common_ItemTooltip_GetMethod_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ItemTooltip_GetMethod_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_GetMethod_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_GetMethod_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_GetMethod_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_GetMethod_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_GetMethod_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ItemTooltip_GetMethod_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_GetMethod_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_ItemTooltip_GetMethod_Base
