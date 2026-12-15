local c_UMG_BigMap_InteriorBulterTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_InteriorBulterTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_InteriorBulterTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_InteriorBulterTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_InteriorBulterTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_InteriorBulterTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_InteriorBulterTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_InteriorBulterTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_InteriorBulterTips_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_InteriorBulterTips_Base
