local SM_RM_SetFakeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_RM_SetFakeData.SubModuleConfig = _SP.MakeClass("Module/MainModule_RoamingMode/SM_RM_SetFakeData/SMC_RM_SetFakeData"):New()
SM_RM_SetFakeData.SystemListConfig = _SP.MakeClass("Module/MainModule_RoamingMode/SM_RM_SetFakeData/SL_RM_SetFakeData"):New()

function SM_RM_SetFakeData:OnConstruct(MainModuleConfig)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local RegionTransition = WorldRegionModule:GetSubModuleSystem("RegionTransition")
    local EnterMapCore = WorldRegionModule:GetSubModuleSystem("EnterMapCore")
    if RegionTransition and EnterMapCore then
      RegionTransition.CurrentMapID = _SP.NetWork.TargetMapID
      EnterMapCore.LogicMapID = _SP.NetWork.TargetMapID
      RegionTransition.CurrentMapData = EnterMapCore:GetCurrentMapData()
    end
  end
end

function SM_RM_SetFakeData:OnInitialize(MainModuleConfig)
end

function SM_RM_SetFakeData:OnUnInitialize()
end

return SM_RM_SetFakeData
