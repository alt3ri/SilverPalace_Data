local lt_MUI_IconState_Default = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_Default:InitState()
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon)
end

function lt_MUI_IconState_Default:OnDestroy()
end

return lt_MUI_IconState_Default
