local c_UMG_BW_IIUI_CloseEye = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_CloseEye:OnInitialize()
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
end

function c_UMG_BW_IIUI_CloseEye:OnUnInitialize()
end

function c_UMG_BW_IIUI_CloseEye:OnShow()
  self:PlayAnimation("In")
end

function c_UMG_BW_IIUI_CloseEye:OnHidden()
end

function c_UMG_BW_IIUI_CloseEye:In_OnAnimationEnd()
  self.InspectItemUISystem:OnEndAnimationEnd()
end

function c_UMG_BW_IIUI_CloseEye:Out_OnAnimationEnd()
end

return c_UMG_BW_IIUI_CloseEye
