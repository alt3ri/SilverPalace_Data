local c_UMG_ActivityAbyssGift_Bg_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityAbyssGift_Bg_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Role_Shadow_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Bg_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Bg_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityAbyssGift_Bg_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ActivityAbyssGift_Bg_Base
