local s_DST_DST_DScenarioTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DST_DST_DScenarioTest:OnConstruct(waitingList)
end

function s_DST_DST_DScenarioTest:OnInitialize(waitingList)
  local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
  if InstanceSystemModule then
    InstanceSystemModule:UpdateMapID(508001001001)
  end
end

function s_DST_DST_DScenarioTest:OnInitializeNetworkData(waitingList)
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if WorldRegion then
    WorldRegion.SubSystems.EnterMapCore.LogicMapID = 508001001001
    WorldRegion.SubSystems.RegionTransition:ReceiveFinishEnterMapMsg(nil)
  end
end

function s_DST_DST_DScenarioTest:OnActive()
end

function s_DST_DST_DScenarioTest:OnClear(waitingList)
end

function s_DST_DST_DScenarioTest:OnUnInitialize()
end

return s_DST_DST_DScenarioTest
