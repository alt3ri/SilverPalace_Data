local c_UMG_SpecialMovePanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialMovePanel_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_SpecialMovePanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SpecialMovePanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SpecialMovePanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_SpecialMovePanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SpecialMovePanel_Base:OnHidden Please override this function on Controller")
end

return c_UMG_SpecialMovePanel_Base
