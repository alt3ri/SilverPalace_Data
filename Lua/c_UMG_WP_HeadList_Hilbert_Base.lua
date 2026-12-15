local c_UMG_WP_HeadList_Hilbert_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HeadList_Hilbert_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HeadListItem04_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_HeadList_Hilbert_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_HeadList_Hilbert_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_HeadList_Hilbert_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_HeadList_Hilbert_Base
