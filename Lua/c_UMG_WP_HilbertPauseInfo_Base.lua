local c_UMG_WP_HilbertPauseInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertPauseInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_HilbertPauseInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertPauseInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertPauseInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertPauseInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertPauseInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_HilbertPauseInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertPauseInfo_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_HilbertPauseInfo_Base
