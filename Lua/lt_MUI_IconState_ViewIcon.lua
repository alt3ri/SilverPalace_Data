local lt_MUI_IconState_ViewIcon = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_ViewIcon:InitState()
  self:SetAndLoadIcon(self.IconObject:GetIconImage())
end

function lt_MUI_IconState_ViewIcon:OnDestroy()
end

return lt_MUI_IconState_ViewIcon
