local c_UMG_LocalToast_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LocalToast_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_LocalToast_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LocalToast_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LocalToast_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LocalToast_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LocalToast_Base:OnShow Please override this function on Controller")
end

function c_UMG_LocalToast_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LocalToast_Base:OnHidden Please override this function on Controller")
end

return c_UMG_LocalToast_Base
