local s_NPCF_NPCP_Preview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_NPCF_NPCP_Preview:OnConstruct(waitingList)
end

function s_NPCF_NPCP_Preview:OnInitialize(waitingList)
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    InstanceSystemModule:UpdateMapID(303001001001)
  end
end

function s_NPCF_NPCP_Preview:OnInitializeNetworkData(waitingList)
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if WorldRegion then
    WorldRegion.SubSystems.EnterMapCore.LogicMapID = 303001001001
    WorldRegion.SubSystems.RegionTransition:ReceiveFinishEnterMapMsg(nil)
  end
end

function s_NPCF_NPCP_Preview:OnActive()
end

function s_NPCF_NPCP_Preview:OnClear(waitingList)
end

function s_NPCF_NPCP_Preview:OnUnInitialize()
end

return s_NPCF_NPCP_Preview
