local lt_MUI_IconState_NPC = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_NPC:InitState()
  self.FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not self.FunctionalNPCModule then
    _SP.Logger.LogError("lt_MUI_IconState_NPC:InitState FunctionalNPCModule is nil")
    return
  end
  self.BindID = self.FunctionalNPCModule:RegisterFunctionalNPCIconChange(self, self.OnStateChange)
  self:OnStateChange(self.TagInfo.TagID)
end

function lt_MUI_IconState_NPC:OnDestroy()
  if self.BindID and self.FunctionalNPCModule then
    self.FunctionalNPCModule:UnregisterFunctionalNPCIconChange(self.BindID)
    self.BindID = nil
  end
end

function lt_MUI_IconState_NPC:OnStateChange(NPCInstanceID)
  if NPCInstanceID ~= self.TagInfo.TagID then
    return
  end
  if not self.FunctionalNPCModule then
    return
  end
  local NPCInfo = self.FunctionalNPCModule:GetFunctionalNPCTrackIconInfoByNPCInstanceID(NPCInstanceID)
  if not NPCInfo then
    _SP.Logger.LogWarn("lt_MUI_IconState_NPC:OnStateChange NPCInfo is nil, NPCInstanceID: %d", NPCInstanceID)
    return
  end
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, NPCInfo.IconID)
end

return lt_MUI_IconState_NPC
