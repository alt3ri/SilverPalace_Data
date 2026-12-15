local lt_MUI_IconState_SurroundHouse = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_SurroundHouse:InitState()
  self.HouseMap = _SP.ModuleManager.CurrentModule.SubModules.House
  self.IconPathTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapIconTable)
  local state = self.HouseMap:GetHouseV2State(self.TagInfo.TagID)
  self.Bind_SurroundHouseStateChange = self.HouseMap:RegisterHouseV2ChangeStateDelegate(self, self.OnSurroundHouseStateChange)
  self:OnSurroundHouseStateChange(self.TagInfo.TagID, state)
end

function lt_MUI_IconState_SurroundHouse:OnSurroundHouseStateChange(HouseID, state)
  if HouseID ~= self.TagInfo.TagID then
    return
  end
  local IconID = self.HouseMap:GetHouseIconID(HouseID, state)
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, IconID)
end

function lt_MUI_IconState_SurroundHouse:OnDestroy()
  if self.Bind_SurroundHouseStateChange then
    self.HouseMap:UnRegisterHouseV2ChangeStateDelegate(self.Bind_SurroundHouseStateChange)
    self.Bind_SurroundHouseStateChange = nil
  end
end

return lt_MUI_IconState_SurroundHouse
