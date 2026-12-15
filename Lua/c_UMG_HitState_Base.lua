local c_UMG_HitState_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HitState_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HitState_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HitState_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:OnShow Please override this function on Controller")
end

function c_UMG_HitState_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HitState_Base:ManyRecover_Anim_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:ManyRecover_Anim_OnAnimationEnd Please override this function on Controller")
end

function c_UMG_HitState_Base:FewRecover_Anim_OnAnimationEnd()
  _SP.Logger.LogWarn("c_UMG_HitState_Base:FewRecover_Anim_OnAnimationEnd Please override this function on Controller")
end

return c_UMG_HitState_Base
