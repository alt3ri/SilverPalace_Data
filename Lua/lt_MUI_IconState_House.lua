local lt_MUI_IconState_House = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_House:InitState()
  self.HouseMap = _SP.ModuleManager.CurrentModule.SubModules.House
  local state = self.HouseMap:GetHouseV2State(self.TagInfo.TagID)
  self.Bind_HouseStateChange = self.HouseMap:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseStateChange)
  self:OnHouseStateChange(self.TagInfo.TagID, state)
end

function lt_MUI_IconState_House:OnHouseStateChange(HouseID, state)
  if HouseID ~= self.TagInfo.TagID then
    return
  end
  local IconID = self.HouseMap:GetHouseIconID(HouseID, state)
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, IconID)
end

function lt_MUI_IconState_House:OnDestroy()
  if self.Bind_HouseStateChange then
    self.HouseMap:UnRegisterHouseV2ChangeStateDelegate(self.Bind_HouseStateChange)
    self.Bind_HouseStateChange = nil
  end
end

return lt_MUI_IconState_House
