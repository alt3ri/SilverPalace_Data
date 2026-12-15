local lt_MUI_IconState_Teleport = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_Teleport:InitState()
  self.LocationPointModule = _SP.ModuleManager.CurrentModule:GetSubModule("LocationPointModule")
  if not self.LocationPointModule then
    _SP.Logger:LogError("LocationPointModule is nil")
    return
  end
  self.BindID = self.LocationPointModule:RegisterTeleportPointStateChange(self, self.OnStateChange)
  self:OnStateChange()
end

function lt_MUI_IconState_Teleport:OnDestroy()
  if self.BindID then
    self.LocationPointModule:UnregisterTeleportPointStateChange(self.BindID)
    self.BindID = nil
  end
end

function lt_MUI_IconState_Teleport:OnStateChange()
  if not self.LocationPointModule then
    _SP.Logger:LogError("LocationPointModule is nil")
    return
  end
  local TeleportPointState = self.LocationPointModule:GetTeleportPointState(self.IconObject.TagInfoWrap.TagInfo.TagID)
  local TagTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TeleportPointStateConfigTable)
  local MapIconID = TagTables[TeleportPointState].MapIconID
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, MapIconID)
end

return lt_MUI_IconState_Teleport
