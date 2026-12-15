local c_UMG_MobileOperation_Hook_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_Hook_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Hook_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Hook_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook_Base:OnShow Please override this function on Controller")
end

function c_UMG_MobileOperation_Hook_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MobileOperation_Hook_Base:BindEvent_SPButton_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook_Base:BindEvent_SPButton_Click_OnPressed Please override this function on Controller")
end

return c_UMG_MobileOperation_Hook_Base
