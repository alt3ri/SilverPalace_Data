local lt_MUI_IconState_IntelExpose = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_IntelExpose:InitState()
  self:SetAndLoadIcon(self.IconObject:GetIconImage())
end

function lt_MUI_IconState_IntelExpose:OnDestroy()
end

return lt_MUI_IconState_IntelExpose
