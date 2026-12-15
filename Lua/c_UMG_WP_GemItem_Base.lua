local c_UMG_WP_GemItem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemItem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_TabBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ItemBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_GemItem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemItem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_GemItem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemItem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_GemItem_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_GemItem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_GemItem_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_GemItem_Base
