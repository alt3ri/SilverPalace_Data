local c_UMG_Common_RedDotIndicator_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_RedDotIndicator_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_Common_RedDotIndicator_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_RedDotIndicator_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_RedDotIndicator_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_RedDotIndicator_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_RedDotIndicator_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_RedDotIndicator_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_RedDotIndicator_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_RedDotIndicator_Base
