local c_UMG_WP_GemEvolution_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemEvolution_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_GemCombine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_GemEvolution_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemEvolution_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_GemEvolution_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemEvolution_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_GemEvolution_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_GemEvolution_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_GemEvolution_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_GemEvolution_Base
