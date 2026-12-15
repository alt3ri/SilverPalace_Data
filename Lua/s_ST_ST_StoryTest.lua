local s_ST_ST_StoryTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_ST_ST_StoryTest.TestMapID = 507001001001

function s_ST_ST_StoryTest:OnConstruct()
  if not _SP.NetWork:IsNetMode() then
    local WorldRegionSubModule = self:GetOtherSubModule("WorldRegionModule")
    local EnterMapCoreSystem = WorldRegionSubModule and WorldRegionSubModule:GetSubModuleSystem("EnterMapCore")
    if EnterMapCoreSystem then
      EnterMapCoreSystem.LogicMapID = s_ST_ST_StoryTest.TestMapID
    end
    local InstanceSystemModule = self:GetOtherSubModule("InstanceSystemModule")
    if InstanceSystemModule then
      InstanceSystemModule:UpdateMapID(s_ST_ST_StoryTest.TestMapID)
    end
  end
end

function s_ST_ST_StoryTest:OnInitialize()
end

function s_ST_ST_StoryTest:OnUnInitialize()
end

return s_ST_ST_StoryTest
